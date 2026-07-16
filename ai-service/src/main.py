import torch  # MUST IMPORT TORCH FIRST ON WINDOWS TO PREVENT DLL CONFLICTS WITH PYQT
import sys
import os
import logging


# Cấu hình logging
logging.basicConfig(
    level=logging.INFO, # Chuyển từ DEBUG sang INFO để bớt rác
    format='%(asctime)s - %(levelname)s - [%(filename)s:%(lineno)d] - %(message)s',
    handlers=[
        logging.FileHandler('fish_counter_debug.log', mode='w'),
        logging.StreamHandler()
    ]
)

# Tắt log của matplotlib
logging.getLogger('matplotlib').setLevel(logging.WARNING)

def main():
    try:
        from PyQt5.QtWidgets import QApplication
        # Import từ cấu trúc mới
        from src.ui.gui import MainWindow
        from src.core.fish_counter import FishCounter
    except ImportError as e:
        logging.error(f"Error importing modules: {e}")
        print(f"Error importing modules: {e}")
        print("Please make sure you are running from the root directory (python run.py).")
        sys.exit(1)

    try:
        # Tạo thư mục dữ liệu nếu chưa tồn tại
        os.makedirs('data/outputs', exist_ok=True)
        
        # Kiểm tra model
        model_path = os.path.join("models", "best.pt")
        if not os.path.exists(model_path):
            # Fallback tìm trong thư mục gốc hoặc models
            if os.path.exists("best.pt"):
                 model_path = "best.pt"
            else:
                logging.warning(f"Model file not found at {model_path}. Checking other locations...")
        
        # Kiểm tra video (để test)
        video_path = "1.mp4"
        if not os.path.exists(video_path):
            logging.warning(f"Video file '{video_path}' not found!")
        
        app = QApplication(sys.argv)
        
        # Thêm parser để đọc order_id và video_path từ dòng lệnh
        import argparse
        parser = argparse.ArgumentParser()
        parser.add_argument('--order_id', type=str, default=None)
        parser.add_argument('--video_path', type=str, default=None)
        args, unknown = parser.parse_known_args()
        
        # Khởi tạo bộ đếm cá với đường dẫn model
        fish_counter = FishCounter(model_path=model_path)  
        fish_counter.set_counting_method("statistical")
        
        # Cấu hình các tham số nếu có từ CLI
        if args.order_id:
            fish_counter.current_order_id = args.order_id
            logging.info(f"Loaded order_id from command line: {args.order_id}")
        if args.video_path:
            # Ưu tiên sử dụng video truyền vào thay vì video mặc định
            fish_counter.current_video_path = args.video_path
            logging.info(f"Loaded video_path from command line: {args.video_path}")
        elif os.path.exists(video_path):
            fish_counter.current_video_path = video_path
        
        # Khởi tạo cửa sổ chính
        window = MainWindow(fish_counter)
        window.show()
        
        # Khởi chạy ứng dụng
        sys.exit(app.exec_())
    except Exception as e:
        logging.error(f"Error in main: {e}")
        print(f"An error occurred: {e}")
        sys.exit(1)

if __name__ == '__main__':
    main()