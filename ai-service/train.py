from ultralytics import YOLO
import argparse

def train_yolo_seg(data_path, model_size='n', epochs=50, img_size=640, batch_size=16, weights=None):
    import os
    # Tự động hiệu chỉnh đường dẫn 'path' trong file yaml sang tuyệt đối của máy hiện tại
    if os.path.exists(data_path):
        try:
            abs_dataset_dir = os.path.dirname(os.path.abspath(data_path))
            with open(data_path, 'r', encoding='utf-8') as f:
                lines = f.readlines()
            
            new_lines = []
            for line in lines:
                if line.strip().startswith('path:'):
                    new_lines.append(f"path: {abs_dataset_dir} # Tự động hiệu chỉnh tuyệt đối bởi AquaTrade AI\n")
                else:
                    new_lines.append(line)
            
            with open(data_path, 'w', encoding='utf-8') as f:
                f.writelines(new_lines)
            print(f"✅ Đã tự động cập nhật 'path' trong {data_path} thành: {abs_dataset_dir}")
        except Exception as e:
            print(f"⚠️ Không thể cập nhật path trong yaml: {e}")

    if weights:
        model_name = weights
        print(f"Tiếp tục training từ model: {model_name}")
    else:
        model_name = f"yolov8{model_size}-seg.pt"
        print(f"Training mới từ model: {model_name}")
        
    model = YOLO(model_name) 
    
    model.train(data=data_path, epochs=epochs, imgsz=img_size, batch=batch_size)
    print("\nTraining hoàn tất! Kiểm tra kết quả tại thư mục 'runs/segment/train/'.")

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--data", type=str, required=True, help="Đường dẫn đến dataset.yaml")
    parser.add_argument("--size", type=str, default="n", choices=["n", "s", "m", "l", "x"], help="Kích thước mô hình (n, s, m, l, x)")
    parser.add_argument("--epochs", type=int, default=50, help="Số epochs để train")
    parser.add_argument("--imgsz", type=int, default=640, help="Kích thước ảnh đầu vào")
    parser.add_argument("--batch", type=int, default=16, help="Batch size")
    parser.add_argument("--weights", type=str, default=None, help="Đường dẫn model để fine-tune (ví dụ: best.pt)")
    
    args = parser.parse_args()
    train_yolo_seg(args.data, args.size, args.epochs, args.imgsz, args.batch, args.weights)
