# 🚀 DeskSpot Deployment & Submission Guide
**Event:** AWS ShipIt Challenge 2026 (AWS & Techfest, IIT Bombay)  
**Deadline:** 27 November 2026  
**Project:** DeskSpot — Real-Time Campus Study Space & Library Seat Finder

---

## ⚡ Method A: 5-Minute AWS Console Setup (No CLI Required)

### 1. Create DynamoDB Table (1 Minute)
1. Go to AWS Console $\to$ **DynamoDB** $\to$ Click **Create table**.
2. **Table name:** `DeskSpotSeats`
3. **Partition key:** `zone_id` (Type: `String`)
4. **Table settings:** Select **Customize settings** $\to$ Under Read/write capacity settings, choose **On-demand** (100% Free Tier).
5. Click **Create table**.

### 2. Create Lambda Function (2 Minutes)
1. Go to AWS Console $\to$ **Lambda** $\to$ Click **Create function**.
2. **Function name:** `DeskSpotBackend`
3. **Runtime:** Python 3.12 (or 3.11).
4. **Architecture:** `x86_64`.
5. Under **Execution role**, select *Create a new role with basic Lambda permissions*.
6. Click **Create function**.
7. In the Code tab:
   * Delete existing code.
   * Open `DeskSpot/backend/lambda_function.py`, copy all contents, and paste into `lambda_function.py` in the Lambda editor.
   * Click **Deploy**.
8. Attach DynamoDB permission:
   * Go to **Configuration** tab $\to$ **Permissions** $\to$ Click on the Execution Role name.
   * In IAM, click **Add permissions** $\to$ **Attach policies** $\to$ Search `AmazonDynamoDBFullAccess` and attach it.

### 3. Create API Gateway (2 Minutes)
1. Go to AWS Console $\to$ **API Gateway** $\to$ Click **Create API**.
2. Under **HTTP API**, click **Build**.
3. **API name:** `DeskSpotApi`.
4. Click **Next** $\to$ Click **Add Integration**:
   * Type: **Lambda**
   * Lambda function: Select `DeskSpotBackend`.
5. Configure Routes:
   * Method: `ANY`, Resource path: `/{proxy+}` (or add explicit `GET /zones`, `POST /occupancy`, `POST /reserve`).
6. Click **Next** $\to$ **Next** $\to$ **Create**.
7. In the left sidebar, click **CORS** $\to$ Click **Configure**:
   * Access-Control-Allow-Origin: `*`
   * Access-Control-Allow-Methods: `GET, POST, OPTIONS`
   * Click **Save**.
8. Copy your **Invoke URL** (e.g., `https://abcdefgh.execute-api.ap-south-1.amazonaws.com`).

### 4. Deploy Frontend (1 Minute)
1. **Option 1 (AWS Amplify — Easiest):**
   * Go to AWS Console $\to$ **AWS Amplify**.
   * Choose **Deploy without Git** $\to$ Drag and drop the `DeskSpot/frontend` folder or `index.html`.
   * You get an instant secure `https://main.d123456.amplifyapp.com` URL!
2. **Option 2 (S3 Static Hosting):**
   * Create an S3 bucket `deskspot-campus-yourname`.
   * Enable Static Website Hosting, set index to `index.html`.
   * Upload `DeskSpot/frontend/index.html`.

---

## 🎬 75-Second Demo Video Script (Winning Structure)

Record this using OBS, Loom, or Mac QuickTime Screen Recording:

* **[00:00 - 00:15] The Campus Problem:**
  > *"Every exam season at our campus, students waste 20 to 30 minutes walking to the central library or computer center only to find zero available desks or non-functional charging ports."*

* **[00:15 - 00:45] Live DeskSpot Demo:**
  > *"This is DeskSpot. In real-time, students can see the exact occupancy across the 2nd Floor Silent Zone, Ground Reading Hall, and Computing Cluster before leaving their hostel rooms. Watch: when I tap 'Check In' or 'Take Desk' on the 2nd Floor, the occupancy updates instantly across the system."*

* **[00:45 - 01:05] The Reservation & Auto-Release Feature:**
  > *"Students walking from distant hostels can place a 30-minute hold on a desk with their roll number. If unverified on arrival, Amazon DynamoDB's Time-To-Live (TTL) automatically releases the seat to prevent hoarding."*

* **[01:05 - 01:25] AWS Free Tier Serverless Architecture:**
  > *"DeskSpot is built completely on AWS Free Tier using AWS Lambda, Amazon API Gateway, and Amazon DynamoDB, hosted directly on S3 and CloudFront. It costs zero dollars, scales to thousands of concurrent campus students, and eliminates the daily library rush. Thank you!"*

---

## 📝 Official Submission Checklist

1. **Step 1:** Create AWS Builder Center profile and claim alias at [builder.aws.com](https://builder.aws.com/).
2. **Step 2:** Verify student status through SheerID at [builder.aws.com/student-rewards/](https://builder.aws.com/student-rewards/).
3. **Step 3:** Push `DeskSpot` code to a public GitHub repository.
4. **Step 4:** Record the 60–90 second video demo and upload to YouTube (Unlisted) or Google Drive.
5. **Step 5:** Submit before **27 November 2026** at [techfest.org/aws-shipit-challenge](https://techfest.org/aws-shipit-challenge):
   * Your AWS Builder Alias
   * Project GitHub URL
   * Working Demo / Website URL
   * Video link
