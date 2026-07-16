import os
import sys
import logging
import json
from celery_app import celery_app
from headless_runner import run_counting

logger = logging.getLogger("CeleryTasks")

@celery_app.task(name="tasks.count_fish_task", bind=True)
def count_fish_task(self, video_path: str, order_id: str):
    logger.info(f"Celery task started for order {order_id} with video: {video_path}")
    try:
        # Update Celery state to STARTED
        self.update_state(state='STARTED', meta={'message': 'AI counting started'})
        
        result = run_counting(video_path, order_id)
        if result is None:
            raise ValueError("Counting failed to start or failed to complete.")
            
        logger.info(f"Celery task successfully completed for order {order_id}. Result: {result}")
        return result
    except Exception as e:
        logger.error(f"Error in Celery task count_fish_task: {e}")
        
        # In case of failure, try to notify Java Backend about the failure
        try:
            from api_server import AiJobRequest, fail_job
            
            # Read job config to retrieve callbackUrl and proofId
            config_path = os.path.join("data", "outputs", f"job_{order_id}.json")
            proof_id = "ERROR"
            callback_url = None
            
            if os.path.exists(config_path):
                try:
                    with open(config_path, 'r', encoding='utf-8') as f:
                        conf = json.load(f)
                        callback_url = conf.get("callbackUrl")
                        proof_id = conf.get("proofId")
                except Exception as ce:
                    logger.error(f"Could not read job config in Celery failure handler: {ce}")
            
            job_mock = AiJobRequest(
                orderId=order_id,
                videoUrl=video_path,
                proofId=proof_id,
                callbackUrl=callback_url
            )
            fail_job(job_mock, f"Celery task execution failed: {str(e)}", notify_backend=True)
        except Exception as err:
            logger.error(f"Could not notify backend of task failure: {err}")
        
        raise e
