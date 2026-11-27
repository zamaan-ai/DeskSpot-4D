#!/usr/bin/env bash
# 🚀 DeskSpot 4D — 1-Click Automated Cloud Deployment Script
# Automatically provisions DynamoDB, Lambda, and API Gateway in ap-southeast-2 using your authenticated AWS CLI.

set -euo pipefail

REGION="ap-southeast-2"
PROFILE="default"
TABLE_NAME="DeskSpotSeats"
FUNCTION_NAME="DeskSpotBackend"
API_NAME="DeskSpotApi"

echo "=================================================="
echo "  Deploying DeskSpot 4D to AWS ($REGION)"
echo "=================================================="

# 1. Check STS Caller Identity
echo "--> Verifying AWS Credentials..."
CALLER_ID=$(aws sts get-caller-identity --profile "$PROFILE" --query "Arn" --output text)
echo "Authenticated as: $CALLER_ID"

# 2. Create DynamoDB Table if it doesn't exist
echo "--> Provisioning Amazon DynamoDB Table: $TABLE_NAME..."
if aws dynamodb describe-table --table-name "$TABLE_NAME" --region "$REGION" --profile "$PROFILE" >/dev/null 2>&1; then
  echo "Table $TABLE_NAME already exists."
else
  aws dynamodb create-table \
    --table-name "$TABLE_NAME" \
    --attribute-definitions AttributeName=zone_id,AttributeType=S \
    --key-schema AttributeName=zone_id,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region "$REGION" \
    --profile "$PROFILE"
  echo "Table $TABLE_NAME created. Waiting for ACTIVE state..."
  aws dynamodb wait table-exists --table-name "$TABLE_NAME" --region "$REGION" --profile "$PROFILE"
  
  # Enable TTL on expires_at_timestamp
  echo "Enabling TTL on $TABLE_NAME..."
  aws dynamodb update-time-to-live \
    --table-name "$TABLE_NAME" \
    --time-to-live-specification "Enabled=true, AttributeName=expires_at_timestamp" \
    --region "$REGION" \
    --profile "$PROFILE" || true
fi

# 3. Package Lambda Code
echo "--> Packaging Lambda function..."
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMP_ZIP="$(mktemp -t deskspot_lambda.XXXXXX).zip"
cd "$DIR/backend"
zip -j "$TEMP_ZIP" lambda_function.py

# 4. Get or Create IAM Role for Lambda
ROLE_NAME="DeskSpotLambdaRole"
echo "--> Checking IAM Execution Role: $ROLE_NAME..."
ROLE_ARN=$(aws iam get-role --role-name "$ROLE_NAME" --query "Role.Arn" --output text 2>/dev/null || true)

if [ -z "$ROLE_ARN" ]; then
  echo "Creating IAM role $ROLE_NAME..."
  TRUST_POLICY='{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"lambda.amazonaws.com"},"Action":"sts:AssumeRole"}]}'
  ROLE_ARN=$(aws iam create-role --role-name "$ROLE_NAME" --assume-role-policy-document "$TRUST_POLICY" --query "Role.Arn" --output text)
  
  aws iam attach-role-policy --role-name "$ROLE_NAME" --policy-arn "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  aws iam attach-role-policy --role-name "$ROLE_NAME" --policy-arn "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess"
  echo "Role created. Sleeping 10 seconds for IAM propagation..."
  sleep 10
fi

# 5. Create or Update Lambda Function
echo "--> Deploying AWS Lambda Function: $FUNCTION_NAME..."
if aws lambda get-function --function-name "$FUNCTION_NAME" --region "$REGION" --profile "$PROFILE" >/dev/null 2>&1; then
  aws lambda update-function-code \
    --function-name "$FUNCTION_NAME" \
    --zip-file "fileb://$TEMP_ZIP" \
    --region "$REGION" \
    --profile "$PROFILE" >/dev/null
  echo "Lambda function code updated."
else
  aws lambda create-function \
    --function-name "$FUNCTION_NAME" \
    --runtime python3.12 \
    --role "$ROLE_ARN" \
    --handler lambda_function.lambda_handler \
    --zip-file "fileb://$TEMP_ZIP" \
    --timeout 10 \
    --memory-size 128 \
    --environment "Variables={DYNAMODB_TABLE=$TABLE_NAME}" \
    --region "$REGION" \
    --profile "$PROFILE" >/dev/null
  echo "Lambda function created."
fi
rm -f "$TEMP_ZIP"

# 6. Create or Get HTTP API Gateway
echo "--> Configuring Amazon API Gateway (v2)..."
API_ID=$(aws apigatewayv2 get-apis --region "$REGION" --profile "$PROFILE" --query "Items[?Name=='$API_NAME'].ApiId" --output text 2>/dev/null || true)

if [ -z "$API_ID" ]; then
  API_ID=$(aws apigatewayv2 create-api \
    --name "$API_NAME" \
    --protocol-type HTTP \
    --cors-configuration "AllowOrigins=[\"*\"],AllowMethods=[\"GET\",\"POST\",\"OPTIONS\"],AllowHeaders=[\"*\"]" \
    --region "$REGION" \
    --profile "$PROFILE" \
    --query "ApiId" --output text)
  echo "Created API Gateway: $API_ID"
fi

LAMBDA_ARN=$(aws lambda get-function --function-name "$FUNCTION_NAME" --region "$REGION" --profile "$PROFILE" --query "Configuration.FunctionArn" --output text)

# Check / Create Integration
INTEGRATION_ID=$(aws apigatewayv2 get-integrations --api-id "$API_ID" --region "$REGION" --profile "$PROFILE" --query "Items[0].IntegrationId" --output text 2>/dev/null || true)
if [ -z "$INTEGRATION_ID" ] || [ "$INTEGRATION_ID" = "None" ]; then
  INTEGRATION_ID=$(aws apigatewayv2 create-integration \
    --api-id "$API_ID" \
    --integration-type AWS_PROXY \
    --integration-uri "$LAMBDA_ARN" \
    --payload-format-version "2.0" \
    --region "$REGION" \
    --profile "$PROFILE" \
    --query "IntegrationId" --output text)
fi

# Create default route /{proxy+}
aws apigatewayv2 create-route \
  --api-id "$API_ID" \
  --route-key 'ANY /{proxy+}' \
  --target "integrations/$INTEGRATION_ID" \
  --region "$REGION" \
  --profile "$PROFILE" 2>/dev/null || true

aws apigatewayv2 create-route \
  --api-id "$API_ID" \
  --route-key '$default' \
  --target "integrations/$INTEGRATION_ID" \
  --region "$REGION" \
  --profile "$PROFILE" 2>/dev/null || true

# Add Lambda Permission for API Gateway
ACCOUNT_ID=$(aws sts get-caller-identity --profile "$PROFILE" --query "Account" --output text)
aws lambda add-permission \
  --function-name "$FUNCTION_NAME" \
  --statement-id "ApiGatewayInvoke-$API_ID" \
  --action lambda:InvokeFunction \
  --principal apigateway.amazonaws.com \
  --source-arn "arn:aws:execute-api:$REGION:$ACCOUNT_ID:$API_ID/*" \
  --region "$REGION" \
  --profile "$PROFILE" 2>/dev/null || true

API_ENDPOINT="https://$API_ID.execute-api.$REGION.amazonaws.com"

echo ""
echo "=================================================="
echo "  🎉 CLOUD DEPLOYMENT COMPLETED SUCCESSFULLY!"
echo "=================================================="
echo "API Endpoint: $API_ENDPOINT"
echo "DynamoDB:     $TABLE_NAME"
echo "Lambda:       $FUNCTION_NAME"
echo "Region:       $REGION"
echo "=================================================="
echo "Copy your API endpoint above and paste it into the top bar of http://localhost:3000"
