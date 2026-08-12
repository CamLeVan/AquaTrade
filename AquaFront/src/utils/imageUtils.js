export const DEFAULT_FISH_IMAGE = 'https://images.unsplash.com/photo-1522069169874-c58ec4b76be5?w=800&auto=format&fit=crop&q=80';

export const getSafeImageUrl = (url) => {
  if (!url || typeof url !== 'string' || !url.trim()) {
    return DEFAULT_FISH_IMAGE;
  }
  
  let trimmed = url.trim();
  
  // Tự động chuyển đổi localhost:8080 thành IP mạng LAN hiện tại nếu truy cập từ thiết bị ngoài
  if (trimmed.includes('localhost:8080') && window.location.hostname !== 'localhost' && window.location.hostname !== '127.0.0.1') {
    trimmed = trimmed.replace('localhost:8080', `${window.location.hostname}:8080`);
  }

  // Thay thế placeholder.com bị kẹt/lỗi bằng ảnh Unsplash chất lượng cao
  if (trimmed.includes('via.placeholder.com')) {
    return DEFAULT_FISH_IMAGE;
  }

  return trimmed;
};

export const handleImageError = (e, fallbackUrl = DEFAULT_FISH_IMAGE) => {
  if (e && e.target) {
    e.target.onerror = null; // Tránh loop vô tận
    e.target.src = fallbackUrl;
  }
};
