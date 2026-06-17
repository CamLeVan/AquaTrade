# AquaTrade AI

AquaTrade AI is a service-oriented aquaculture seed trading platform that combines a Java Spring Boot backend, realtime WebSocket delivery, and YOLOv8-based fish counting to make buyer-seller transactions more transparent.

The project was built as an academic capstone-style system and demoed in a multi-machine LAN environment. My main contribution was the Java backend: REST APIs, order and escrow workflows, AI callback handling, realtime event publishing, and integration testing.

## Highlights

- Built a Spring Boot core backend for users, listings, orders, wallets, escrow settlement, admin approval, chat, and AI verification.
- Integrated a FastAPI AI service that runs YOLOv8 fish counting and sends verified results back to the core backend.
- Added a dedicated realtime gateway using Redis Pub/Sub and WebSocket/STOMP so buyers and sellers receive order and AI counting updates without refreshing the page.
- Implemented multi-batch AI proof aggregation for orders where the requested quantity is counted across several video batches.
- Stored AI evidence with count result, proof image URL, batch metadata, and SHA-256 proof hash.
- Added automated tests for order workflows, realtime event publishing, access checks, and WebSocket routing.

## My Role

Role: Team Leader and Backend Developer

Main work:

- Designed backend domain flows for marketplace listings, order lifecycle, wallet balance changes, and escrow payout.
- Developed Spring Boot APIs and service-layer logic for order creation, AI verification, admin review, and payout approval.
- Integrated Core Backend with AI Service through internal callback APIs.
- Published backend events to Redis and routed them through the realtime WebSocket service.
- Coordinated multi-machine LAN demo setup and debugging.

## Architecture

This project is best described as a service-oriented distributed system. The core business logic is centralized in the Spring Boot backend, while AI inference and realtime delivery are separated into supporting services.

```mermaid
flowchart LR
    Buyer["Buyer / Seller Web UI"] --> Frontend["AquaFront React"]
    Frontend --> Core["Core Backend<br/>Spring Boot"]
    Core --> DB["PostgreSQL"]
    Core --> Redis["Redis Pub/Sub"]
    Core --> AI["AI Service<br/>FastAPI + YOLOv8"]
    AI --> Cloudinary["Cloudinary Evidence Image"]
    AI --> Core
    Redis --> Realtime["Realtime Service<br/>WebSocket/STOMP"]
    Realtime --> Frontend
```

## Main Flow

1. Buyer creates an order and the core backend locks the payment in escrow.
2. Seller uploads or selects a fish batch video from the web UI.
3. Core Backend creates a pending digital proof and sends an AI counting job to the FastAPI service.
4. AI Service opens the PyQt5 counting UI, runs YOLOv8, saves the evidence image, uploads it to Cloudinary, and sends a callback to Core Backend.
5. Core Backend updates the order proof, aggregates batch counts, stores the hash, and publishes an event to Redis.
6. Realtime Service consumes the event and broadcasts it to WebSocket/STOMP topics.
7. Frontend updates the order screen with AI count, total progress, proof image, and verification status.
8. Buyer confirms the result; admin can approve payout; escrow is released to the seller wallet.

## Tech Stack

| Area | Technologies |
| --- | --- |
| Backend | Java 21, Spring Boot, Spring Security, Spring Data JPA, Maven |
| Database | PostgreSQL, H2 for tests |
| Realtime | Redis Pub/Sub, WebSocket, STOMP, SockJS support |
| AI Service | Python, FastAPI, YOLOv8, OpenCV, PyQt5 |
| Frontend | React, Axios, React Router, STOMP client |
| Storage | Cloudinary |
| Testing | JUnit 5, Mockito, Spring Boot Test, React build checks |

## Repository Structure

```text
.
├── AquaFront/          # React web application
├── core-backend/       # Main Spring Boot backend and business logic
├── realtime-service/   # WebSocket/STOMP gateway and Redis event subscriber
├── ai-service/         # FastAPI + YOLOv8 fish counting service
├── scripts/            # LAN demo helper scripts for Machine 1
└── flutter/            # Earlier mobile prototype source
```

## Included AI Model

The trained YOLO model used by the demo is included at:

```text
ai-service/models/best.pt
```

The AI startup script checks this file before launching the FastAPI server.

## Local Setup

### Prerequisites

- Java 21
- Maven
- Node.js 18 or newer
- Python 3.10 or newer
- PostgreSQL
- Redis

Create a PostgreSQL database:

```sql
CREATE DATABASE aquatrade_db;
```

### 1. Core Backend

```powershell
cd core-backend
$env:AI_SERVICE_URL="http://localhost:8000/ai/v1/jobs"
$env:APP_BASEURL="http://localhost:8080"
$env:AQUATRADE_REALTIME_PUBLISH_ENABLED="true"
$env:REDIS_HOST="localhost"
$env:REDIS_PORT="6379"
mvn spring-boot:run
```

Default port:

```text
http://localhost:8080
```

### 2. Realtime Service

```powershell
cd realtime-service
$env:AQUATRADE_REALTIME_REDIS_ENABLED="true"
$env:REDIS_HOST="localhost"
$env:REDIS_PORT="6379"
$env:CORE_BACKEND_URL="http://localhost:8080"
$env:INTERNAL_API_KEY="change-this-for-local-demo"
mvn spring-boot:run
```

Default port:

```text
http://localhost:8090
```

Health check:

```text
http://localhost:8090/actuator/health
```

### 3. AI Service

```powershell
cd ai-service
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
$env:AQUATRADE_INTERNAL_API_KEY="change-this-for-local-demo"
python api_server.py
```

Default port:

```text
http://localhost:8000
```

### 4. Frontend

Create `AquaFront/.env`:

```env
REACT_APP_API_URL=http://localhost:8080/api/v1
REACT_APP_REALTIME_WS_URL=ws://localhost:8090/ws
REACT_APP_REALTIME_SOCKJS_URL=http://localhost:8090/ws-sockjs
REACT_APP_REALTIME_USE_SOCKJS=false
```

Run:

```powershell
cd AquaFront
npm install
npm start
```

Default port:

```text
http://localhost:3000
```

## LAN Demo Setup

For a two-machine demo:

- Machine 1: Windows, AI Service and Realtime Service
- Machine 2: macOS or another host, PostgreSQL, Redis, Core Backend, Frontend
- Machine 3: Browser-only buyer device

Machine 1 helper scripts:

```powershell
.\scripts\check-machine1-lan.ps1
.\scripts\start-machine1-realtime.ps1
.\scripts\start-machine1-ai.ps1
```

Update IP values inside the scripts when the LAN address changes.

## Tests

Frontend production build:

```powershell
cd AquaFront
npm run build
```

Core backend tests:

```powershell
cd core-backend
mvn test
```

Realtime service tests:

```powershell
cd realtime-service
mvn test
```

Latest verified checks:

- AquaFront build: passed with existing ESLint warnings.
- Core Backend: 29 tests passed.
- Realtime Service: 1 smoke test passed.

## Notes For Reviewers

- This is not presented as a fully production-grade microservices platform. It is a service-oriented system built to demonstrate backend workflows, AI integration, realtime communication, and multi-machine deployment.
- Demo configuration is optimized for local/LAN execution. Production deployment should move secrets to environment variables and harden CORS, SSL, database credentials, and internal service authentication.
- The strongest backend areas are order lifecycle modeling, escrow settlement, AI callback APIs, Redis-based event publishing, and WebSocket event routing.

## Author

Le Van Cam  
Backend Developer Intern candidate  
GitHub: `github.com/CamLeVan`
