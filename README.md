# DeskSpot 4D — Campus Spatial Digital Twin 

[![AWS Free Tier](https://img.shields.io/badge/AWS-100%25%20Free%20Tier-FF9900?logo=amazon-aws&logoColor=white)](https://aws.amazon.com/free/)
[![Runtime](https://img.shields.io/badge/Runtime-Python%203.12-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![Database](https://img.shields.io/badge/Database-Amazon%20DynamoDB%20(TTL)-4053D6?logo=amazondynamodb&logoColor=white)](https://aws.amazon.com/dynamodb/)
[![Frontend](https://img.shields.io/badge/WebGL-Three.js%20r128-000000?logo=three.js&logoColor=white)](https://threejs.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

> **DeskSpot 4D** transforms physical university library and campus infrastructure into an intelligent, waste-free spatial digital twin. Built with 60 FPS Three.js WebGL and powered entirely by AWS Serverless architecture, DeskSpot enables students to visualize live desk occupancy, predict rush hours via 24-hour temporal scrubbing, and reserve seats with automated 30-minute holds backed by DynamoDB Time-To-Live (TTL).

---

## 📺 Live Production Links & Demos

* **Official Video Walkthrough:** [https://youtu.be/8wmnoqNBru8](https://youtu.be/8wmnoqNBru8)
* **Live API Gateway Endpoint:** `https://qcznf5ln82.execute-api.ap-southeast-2.amazonaws.com`
* **AWS Region:** `ap-southeast-2` (Sydney)

---

## ⚡ Key Architectural Capabilities

### 1. 🌐 True 3D WebGL Spatial Orbit & Exploded View
* **Three.js Isometric Engine:** 360-degree interactive camera orbit rendering multi-story floor slabs with realistic shadows, specular highlights, and ambient lighting.
* **Exploded Floor Elevation:** Smoothly separates floor slabs along the Y-axis to inspect multi-level congestion simultaneously.

### 2. ⏳ 4D Temporal Predictive Scrubber
* **24-Hour Time Travel:** Simulates campus rush dynamics across Morning, Afternoon, and Peak Night Rush (09:00 PM).
* **Daylight Solar Cycle:** Dynamic Three.js sun positioning and ambient LED shifts mirroring outdoor daylight transitions.

### 3. 🛡️ Architectural Desk Pods & Noise Sensors
* **Physical-to-Digital Mapping:** Floor plans mapped into Silent Zones, Window Pods, and Collaboration Pods.
* **Active Decibel Meters:** Real-time sensor metrics categorizing noise levels (e.g., `28 dB - Silent Study`).

### 4. ⏱️ Amazon DynamoDB Time-To-Live (TTL) Auto-Release
* **Automated Expiration:** Places a 30-minute hold on reserved seats using DynamoDB native TTL (`expires_at_timestamp`).
* **Zero Cron Overhead:** The database automatically purges expired reservations and restores seat availability without requiring scheduled server tasks.

---

## 🏗️ System Architecture

```mermaid
flowchart LR
    Client["Client WebApp (Three.js WebGL)"] -->|"HTTPS / REST"| APIGW["Amazon API Gateway (HTTP API v2)"]
    APIGW -->|"Sub-50ms Lambda Proxy"| Lambda["AWS Lambda (Python 3.12)"]
    Lambda -->|"GetItem / PutItem / UpdateItem"| DDB[("Amazon DynamoDB (On-Demand + TTL)")]
    DDB -.->|"Native TTL Auto-Expire"| AvailableSeats["Auto-Released Seats"]
```

### AWS Cost & Compliance Breakdown

| Component | AWS Service | Tier Specification | Monthly Cost |
| :--- | :--- | :--- | :--- |
| **API Layer** | Amazon API Gateway (v2) | HTTP API (1M requests/mo Free) | **$0.00** |
| **Compute** | AWS Lambda | Python 3.12 (128 MB RAM, 1M invocations/mo) | **$0.00** |
| **Database** | Amazon DynamoDB | On-Demand (25 GB free storage + TTL) | **$0.00** |
| **Hosting** | S3 / CloudFront | Global edge static distribution | **$0.00** |

---

## 🚀 Quickstart & Local Development

### Prerequisites
* Node.js v18+
* Python 3.11+
* AWS CLI v2 configured with active credentials

### 1. Clone & Run Locally
```bash
git clone git@github.com:zamaan-ai/DeskSpot-4D.git
cd DeskSpot-4D
npm install
node server.js
```
Open [http://localhost:3000](http://localhost:3000) in your browser.

### 2. Deploy to AWS in 2 Minutes
```bash
chmod +x deploy_aws.sh
./deploy_aws.sh
```
The script provisions the DynamoDB table, deploys the Lambda function, wires up API Gateway HTTP API v2 with CORS, and outputs your production endpoint.

---

## 📂 Repository Structure

```text
DeskSpot-4D/
├── frontend/
│   └── index.html              # Three.js 3D WebGL Digital Twin & Dashboard UI
├── backend/
│   ├── lambda_function.py      # Python 3.12 Serverless REST controller
│   └── template.yaml           # SAM / CloudFormation template
├── docs/
│   └── DEPLOYMENT_AND_SUBMISSION.md  # Step-by-step AWS deployment verification
├── deploy_aws.sh               # Automated one-click AWS provisioning script
├── server.js                   # High-performance local development server
└── package.json                # Project dependencies
```

---

## 📜 License
Distributed under the MIT License. Built with AWS Serverless and Three.js.
