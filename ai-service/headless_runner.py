import os
import sys
import time
import logging
import json

# Ensure src.core is importable
current_dir = os.path.dirname(os.path.abspath(__file__))
sys.path.append(current_dir)

from src.core.fish_counter import FishCounter

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - [%(filename)s:%(lineno)d] - %(message)s'
)
logger = logging.getLogger("HeadlessRunner")

def run_counting(video_path: str, order_id: str, proof_id: str = None):
    suffix = f"_{proof_id}" if proof_id else ""
    logger.info(f"Starting headless fish counter for order {order_id} proof {proof_id} on video: {video_path}")
    
    # Determine model path
    model_path = os.path.join(current_dir, "models", "best.pt")
    if not os.path.exists(model_path):
        if os.path.exists(os.path.join(current_dir, "best.pt")):
            model_path = os.path.join(current_dir, "best.pt")
            
    # Initialize FishCounter
    fish_counter = FishCounter(model_path=model_path)
    fish_counter.set_counting_method("statistical")
    
    # Start counting
    started = fish_counter.start_counting(video_path=video_path, order_id=order_id, proof_id=proof_id)
    if not started:
        logger.error("Failed to start fish counter.")
        return None
        
    start_time = time.time()
    
    try:
        # Loop over frames
        while fish_counter.is_counting:
            # Check for close flag (allows external interruption)
            flag_path = os.path.join(current_dir, "data", "outputs", f"close_{order_id}{suffix}.flag")
            if os.path.exists(flag_path):
                logger.info(f"Interruption flag detected for order {order_id} proof {proof_id}. Stopping.")
                try:
                    os.remove(flag_path)
                except:
                    pass
                fish_counter.stop_counting()
                break
                
            # process_frame returns: result_frame, current_display_count, elapsed_time, total_biomass, current_fai, has_dead_fish
            result = fish_counter.process_frame()
            frame, count, elapsed, total_biomass, fai, has_dead_fish = result
            
            # If frame is None (end of video)
            if frame is None:
                if not fish_counter.is_counting:
                    # Smart Stop could have triggered
                    break
                else:
                    # End of video reached, force stop
                    fish_counter.stop_counting()
                    break
                    
    except Exception as e:
        logger.error(f"Error in headless loop: {e}")
        fish_counter.stop_counting()
        
    # Calculate final duration
    duration = time.time() - start_time
    logger.info(f"Fish counting completed. Duration: {duration:.1f}s. Final count (95th percentile): {fish_counter.final_count}")
    
    # Save the result (this will upload to Cloudinary and trigger the callback as well!)
    result = fish_counter.save_result(duration)
    if result:
        # Write order specific result file to avoid overwrite in multi-tenant runs
        order_result_path = os.path.join(current_dir, "data", "outputs", f"result_{order_id}{suffix}.json")
        try:
            with open(order_result_path, 'w', encoding='utf-8') as f:
                json.dump(result, f)
            logger.info(f"Saved order-specific result to: {order_result_path}")
        except Exception as err:
            logger.error(f"Failed to save order-specific result: {err}")
    return result

if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument('--order_id', type=str, required=True)
    parser.add_argument('--proof_id', type=str, default=None)
    parser.add_argument('--video_path', type=str, required=True)
    args = parser.parse_args()
    
    run_counting(args.video_path, args.order_id, args.proof_id)
