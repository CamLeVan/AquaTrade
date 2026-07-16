import os
from celery import Celery

# Setup Redis connection details from environment variables
REDIS_HOST = os.environ.get("REDIS_HOST", "localhost")
REDIS_PORT = os.environ.get("REDIS_PORT", "6379")

# Use Redis db 0 for Message Broker, db 1 for Result Backend
BROKER_URL = f"redis://{REDIS_HOST}:{REDIS_PORT}/0"
RESULT_BACKEND = f"redis://{REDIS_HOST}:{REDIS_PORT}/1"

celery_app = Celery(
    "aquatrade_ai",
    broker=BROKER_URL,
    backend=RESULT_BACKEND
)

# Celery configurations
celery_app.conf.update(
    task_serializer='json',
    accept_content=['json'],
    result_serializer='json',
    timezone='Asia/Ho_Chi_Minh',
    enable_utc=True,
    task_track_started=True,     # Track started state for real-time visibility
    task_time_limit=600,         # Maximum execution time of 10 minutes per video
    worker_concurrency=1         # Limit to 1 worker process to prevent GPU/RAM contention
)

if __name__ == "__main__":
    celery_app.start()
