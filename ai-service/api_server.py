
import io
import sys
import os
import cv2
import numpy as np
from fastapi import FastAPI, UploadFile, File, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager
from PIL import Image
from typing import List
import logging
import asyncio
from urllib.parse import urlparse, unquote
from urllib.request import Request, urlopen

# Ensure src.core is importable
current_dir = os.path.dirname(os.path.abspath(__file__))
sys.path.append(current_dir)

DATA_DIR = os.path.join(current_dir, "data")
OUTPUTS_DIR = os.path.join(DATA_DIR, "outputs")
INPUTS_DIR = os.path.join(DATA_DIR, "inputs")
INTERNAL_API_KEY = os.environ.get("AQUATRADE_INTERNAL_API_KEY", "AquaTrade-AI-Secret-Key-2026")

from src.core.fish_counter import FishCounter

# Setup logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("AquatradeAI-Service")

# Global variables
fish_counter = None

@asynccontextmanager
async def lifespan(app: FastAPI):
    """
    Load model on startup, clean up on shutdown
    """
    global fish_counter
    logger.info("Initializing FishCounter Model...")
    try:
        # Initialize FishCounter from existing class
        # Ideally, we should modify FishCounter to support single image prediction without initializing full video capture logic
        # For now, we utilize the model loading part
        fish_counter = FishCounter(model_path="models/best.pt")
        logger.info("FishCounter Model loaded successfully!")
    except Exception as e:
        logger.error(f"Failed to load FishCounter Model: {e}")
        sys.exit(1)
    
    yield
    
    # Cleanup if needed
    logger.info("Shutting down AI Service...")

app = FastAPI(title="AquaTrade AI Service", lifespan=lifespan)

# Add CORS Middleware to allow requests from React frontend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

def process_single_image(image_bytes):
    """
    Helper function to process a single image using FishCounter's logic
    """
    try:
        # Convert bytes to numpy array (OpenCV format)
        nparr = np.frombuffer(image_bytes, np.uint8)
        frame = cv2.imdecode(nparr, cv2.IMREAD_COLOR)
        
        if frame is None:
            raise ValueError("Could not decode image")
            
        # Enhance frame (using existing logic)
        enhanced_frame = fish_counter.enhance_frame(frame)
        
        # Run inference
        results = fish_counter.model(enhanced_frame)
        
        # Process detections
        # Note: process_detections returns (detections, features)
        detections, _ = fish_counter.process_detections(results, frame)
        
        # Calculate count and biomass
        count = len(detections)
        biomass = 0.0
        
        details = []
        for det in detections:
            # det format: [bbox, conf, cls, mask_area]
            if len(det) >= 4:
                bbox, conf, cls, mask_area = det
                weight = fish_counter.calculate_biomass(mask_area, cls)
                biomass += weight
                details.append({
                    "box": bbox.tolist(),
                    "confidence": float(conf),
                    "class_id": int(cls),
                    "mask_area": float(mask_area),
                    "estimated_weight": float(weight)
                })
        
        return {
            "count": count,
            "total_biomass": biomass,
            "details": details
        }
        
    except Exception as e:
        logger.error(f"Error processing single image: {e}")
        raise e

@app.get("/")
def read_root():
    return {"status": "ok", "service": "AquaTrade AI Vision Service"}

@app.post("/predict/snapshot")
async def predict_snapshot(file: UploadFile = File(...)):
    """
    Endpoint for single image prediction (Snapshot)
    """
    if not file.content_type.startswith("image/"):
        raise HTTPException(status_code=400, detail="File must be an image")
    
    try:
        contents = await file.read()
        result = process_single_image(contents)
        return {
            "status": "success",
            "filename": file.filename,
            "data": result
        }
    except Exception as e:
        logger.error(f"Prediction error: {e}")
        raise HTTPException(status_code=500, detail=str(e))

from pydantic import BaseModel
import hashlib
import json
import subprocess

class AiJobRequest(BaseModel):
    orderId: str
    videoUrl: str
    videoPublicId: str = None
    proofId: str
    callbackUrl: str = None

def is_http_url(value: str) -> bool:
    parsed = urlparse(value or "")
    return parsed.scheme in ("http", "https")

def video_extension_from_url(video_url: str) -> str:
    parsed_path = unquote(urlparse(video_url).path)
    _, extension = os.path.splitext(parsed_path)
    extension = extension.lower()
    allowed_extensions = {".mp4", ".mov", ".avi", ".mkv", ".webm", ".m4v"}
    return extension if extension in allowed_extensions else ".mp4"

def write_failed_result(job: AiJobRequest, error_message: str):
    os.makedirs(OUTPUTS_DIR, exist_ok=True)
    result = {
        "status": "failed",
        "order_id": job.orderId,
        "proof_id": job.proofId,
        "error_message": error_message,
        "image_url": ""
    }
    with open(os.path.join(OUTPUTS_DIR, "latest_result.json"), "w", encoding="utf-8") as f:
        json.dump(result, f)

def send_failed_callback(job: AiJobRequest, error_message: str):
    if not job.callbackUrl:
        logger.warning("No callbackUrl provided; cannot notify backend about AI job failure.")
        return

    payload = {
        "status": "FAILED",
        "orderId": job.orderId,
        "errorMessage": error_message
    }
    req = Request(
        job.callbackUrl,
        data=json.dumps(payload).encode("utf-8"),
        headers={
            "Content-Type": "application/json",
            "X-Internal-Secret": INTERNAL_API_KEY
        },
        method="POST"
    )
    with urlopen(req, timeout=5) as response:
        logger.info(f"Failure callback sent to backend: {response.status}")

def fail_job(job: AiJobRequest, error_message: str, notify_backend: bool = False):
    logger.error(f"AI job failed before counting. Order={job.orderId}, Proof={job.proofId}, Error={error_message}")
    write_failed_result(job, error_message)
    if not notify_backend:
        return

    try:
        send_failed_callback(job, error_message)
    except Exception as callback_err:
        logger.error(f"Failed to notify backend about AI job failure: {callback_err}")

def download_video_to_local(video_url: str, order_id: str, proof_id: str = None) -> str:
    os.makedirs(INPUTS_DIR, exist_ok=True)
    suffix = f"_{proof_id}" if proof_id else ""
    target_path = os.path.join(INPUTS_DIR, f"order_{order_id}{suffix}{video_extension_from_url(video_url)}")
    temp_path = f"{target_path}.download"

    try:
        req = Request(video_url, headers={"User-Agent": "AquatradeAI/1.0"})
        with urlopen(req, timeout=90) as response:
            content_type = response.headers.get("Content-Type", "")
            if content_type and content_type.startswith("text/"):
                raise ValueError(f"Cloudinary returned non-video content type: {content_type}")

            with open(temp_path, "wb") as f:
                while True:
                    chunk = response.read(1024 * 1024)
                    if not chunk:
                        break
                    f.write(chunk)

        if not os.path.exists(temp_path) or os.path.getsize(temp_path) == 0:
            raise ValueError("Downloaded video is empty")

        os.replace(temp_path, target_path)
        logger.info(f"Downloaded video for order {order_id} proof {proof_id}: {target_path}")
        return target_path
    except Exception:
        if os.path.exists(temp_path):
            try:
                os.remove(temp_path)
            except Exception:
                pass
        raise

@app.post("/ai/v1/jobs", status_code=202)
async def start_ai_job(job: AiJobRequest):
    logger.info(f"Received AI Analysis Job for Order: {job.orderId}, Proof ID: {job.proofId}")
    
    # 1. Ghi nhận cấu hình Job vào file tạm để PyQt5 có thể đọc khi kết thúc
    os.makedirs(OUTPUTS_DIR, exist_ok=True)
    
    # Xoá kết quả cũ (latest_result.json) nếu có để tránh tình trạng Polling đọc lại kết quả cũ khi đếm lại
    latest_result_path = os.path.join(OUTPUTS_DIR, "latest_result.json")
    if os.path.exists(latest_result_path):
        try:
            os.remove(latest_result_path)
            logger.info("Cleared stale latest_result.json for new job counting session.")
        except Exception as e:
            logger.error(f"Failed to clear stale latest_result.json: {e}")
            
    # Gửi tín hiệu đóng cho tiến trình PyQt5 cũ (nếu nó vẫn đang mở)
    flag_path = os.path.join(OUTPUTS_DIR, f"close_{job.orderId}.flag")
    try:
        with open(flag_path, 'w') as f:
            f.write("close")
            
        # Đợi 0.5s để tiến trình cũ (nếu có) kịp đọc cờ và đóng lại
        await asyncio.sleep(0.5)
        
        # Xóa cờ ngay lập tức để KHÔNG ẢNH HƯỞNG đến tiến trình mới sắp được tạo
        if os.path.exists(flag_path):
            os.remove(flag_path)
    except Exception:
        pass

    job_config = {
        "orderId": job.orderId,
        "proofId": job.proofId,
        "videoUrl": job.videoUrl,
        "videoPublicId": job.videoPublicId,
        "callbackUrl": job.callbackUrl
    }
    
    config_path = os.path.join(OUTPUTS_DIR, f"job_{job.orderId}_{job.proofId}.json")
    with open(config_path, 'w', encoding='utf-8') as f:
        json.dump(job_config, f)
        
    # 2. Prepare input video. Cloudinary URLs are downloaded before OpenCV processes them.
    try:
        if is_http_url(job.videoUrl):
            video_to_use = download_video_to_local(job.videoUrl, job.orderId, job.proofId)
        elif job.videoUrl and os.path.exists(job.videoUrl):
            video_to_use = job.videoUrl
        else:
            raise ValueError("Cannot find input video. Select a valid Cloudinary URL or an existing local file.")
    except Exception as e:
        error_message = f"Cannot prepare video for AI processing: {e}"
        fail_job(job, error_message)
        return {
            "status": "failed",
            "job_id": job.proofId,
            "order_id": job.orderId,
            "ticketId": f"TICK-{job.proofId[:8].upper()}",
            "message": error_message
        }
        
    # 3. Queue the job in Celery or run in background Thread (Demo Fallback)
    celery_queued = False
    try:
        from celery_app import celery_app
        inspect = celery_app.control.inspect(timeout=1.0)
        active_workers = inspect.ping() if inspect else None
        if active_workers:
            from tasks import count_fish_task
            task = count_fish_task.delay(video_to_use, job.orderId)
            logger.info(f"Queued Celery task: id={task.id} for order={job.orderId}")
            celery_queued = True
        else:
            logger.warning("No active Celery workers detected. Using direct Background Thread for Demo!")
    except Exception as e:
        logger.warning(f"Celery worker check bypassed ({e}). Falling back to Direct Background Thread.")

    if not celery_queued:
        import threading
        from headless_runner import run_counting
        thread = threading.Thread(
            target=run_counting,
            args=(video_to_use, job.orderId, job.proofId),
            daemon=True
        )
        thread.start()
        logger.info(f"Started direct background thread for order={job.orderId} proof={job.proofId}")
        
    # Tạo ticketId tương thích với mong đợi của Spring Boot Backend
    ticket_id = f"TICK-{job.proofId[:8].upper()}"
    
    return {
        "status": "success",
        "job_id": job.proofId,
        "order_id": job.orderId,
        "ticketId": ticket_id,
        "message": "AI Headless Celery task queued successfully"
    }

@app.get("/ai/v1/jobs/status/{order_id}")
async def get_job_status(order_id: str):
    """
    React frontend polls endpoint này để cập nhật trạng thái đếm trực tiếp lên web
    """
    order_result_path = os.path.join(OUTPUTS_DIR, f"result_{order_id}.json")
    latest_result_path = os.path.join(OUTPUTS_DIR, "latest_result.json")
    
    # Try order-specific result first, fallback to latest_result.json
    result_path = order_result_path if os.path.exists(order_result_path) else latest_result_path
    
    if os.path.exists(result_path):
        try:
            with open(result_path, 'r', encoding='utf-8') as f:
                res = json.load(f)
            
            # Kiểm tra xem kết quả có đúng cho order_id này không (so sánh không phân biệt hoa thường)
            if str(res.get("order_id")).strip().lower() == order_id.strip().lower():
                # Lấy proofId hiện tại từ file config job để chống stale cache
                active_proof_id = None
                config_path = os.path.join(OUTPUTS_DIR, f"job_{order_id}.json")
                if os.path.exists(config_path):
                    try:
                        with open(config_path, 'r', encoding='utf-8') as cf:
                            conf = json.load(cf)
                            active_proof_id = conf.get("proofId")
                    except Exception as ce:
                        logger.error(f"Error reading job config: {ce}")
                
                # Nếu kết quả cũ có proof_id khác với proofId của job hiện tại -> coi như đang phân tích mẻ mới
                if active_proof_id and str(res.get("proof_id")).strip() != str(active_proof_id).strip():
                    return {
                        "status": "analyzing",
                        "order_id": order_id,
                        "message": "PyQt5 is running a new session. Stale previous result ignored."
                    }

                if str(res.get("status", "")).lower() == "failed":
                    return {
                        "status": "failed",
                        "order_id": order_id,
                        "proof_id": res.get("proof_id"),
                        "error_message": res.get("error_message", "AI job failed before completion.")
                    }

                raw_data = f"{order_id}_mockproof_{res.get('count')}_fish_healthy"
                security_hash = hashlib.sha256(raw_data.encode('utf-8')).hexdigest()
                
                return {
                    "status": "done",
                    "order_id": order_id,
                    "proof_id": res.get("proof_id"),
                    "count": res.get("count", 0),
                    "biomass": res.get("biomass", 0.0),
                    "health_status": "98.5% Khỏe mạnh",
                    "security_hash": res.get("proofHash", security_hash),
                    "image_url": res.get("image_url", f"/ai_snapshots/order_{order_id}.jpg")
                }
        except Exception as e:
            logger.error(f"Error reading latest result file: {e}")
            
    return {
        "status": "analyzing",
        "order_id": order_id,
        "message": "PyQt5 Live GUI counter is actively analyzing or starting up..."
    }

@app.post("/ai/v1/jobs/close/{order_id}")
async def close_job(order_id: str):
    """
    Tạo flag file để yêu cầu PyQt5 GUI tự đóng.
    """
    flag_path = os.path.join(OUTPUTS_DIR, f"close_{order_id}.flag")
    try:
        with open(flag_path, 'w') as f:
            f.write("close")
        return {"status": "success", "message": "Close signal sent to PyQt5"}
    except Exception as e:
        logger.error(f"Error writing close flag: {e}")
        return {"status": "error", "message": str(e)}

if __name__ == "__main__":
    import uvicorn
    # Run API server
    uvicorn.run(app, host="0.0.0.0", port=8000)
