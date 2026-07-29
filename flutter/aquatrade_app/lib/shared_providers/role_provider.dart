import 'package:flutter/material.dart';

/// Vai trò tài khoản trong AquaTrade — CỐ ĐỊNH theo loại tài khoản.
/// KHÔNG chứa trạng thái đăng ký bán (xem [SellerStatus]).
enum UserRole {
  buyer, // người mua (mặc định của mọi tài khoản)
  seller, // đã là người bán được duyệt
  admin, // quản trị hệ thống
}

/// Trạng thái hồ sơ đăng ký người bán — TÁCH RIÊNG khỏi [UserRole].
/// Lý do: 1 user vẫn là Buyer nhưng có thể đang Seller-pending cùng lúc.
/// Không nhồi trạng thái này vào [UserRole] (tránh 1 field cõng 2 khái niệm).
enum SellerStatus {
  none, // chưa đăng ký bán
  pending, // đã gửi hồ sơ, chờ duyệt
  active, // hồ sơ được duyệt → bán được
}

/// Nguồn DUY NHẤT cho logic ẩn/hiện theo vai trò (role-aware).
/// Mọi widget cần biết role/seller-status PHẢI đọc từ đây, không kiểm tra rải rác.
class RoleProvider with ChangeNotifier {
  RoleProvider({
    UserRole role = UserRole.seller,
    SellerStatus sellerStatus = SellerStatus.active,
  })  : _role = role,
        _sellerStatus = sellerStatus;

  UserRole _role;
  SellerStatus _sellerStatus;

  UserRole get currentRole => _role;
  SellerStatus get sellerStatus => _sellerStatus;

  /// Có quyền bán (hồ sơ đã duyệt) → thấy gian hàng, doanh số, rút tiền...
  /// KHÔNG dùng Role.SELLER làm proxy — chờ SellerStatus chính thức.
  bool get canSell => _sellerStatus == SellerStatus.active;

  /// Chỉ dùng hiển thị Dashboard (bento/hero Buyer vs Seller).
  /// Map tạm từ [UserRole.seller] — KHÔNG tái dùng cho Rút tiền / Gian hàng
  /// (những luồng đó phải dùng [canSell]).
  bool get showSellerDashboard => _role == UserRole.seller;

  /// Đang chờ duyệt hồ sơ người bán.
  bool get isPending => _sellerStatus == SellerStatus.pending;

  /// Người mua thuần túy (chưa đăng ký bán, chưa chờ duyệt).
  bool get isBuyerOnly => _sellerStatus == SellerStatus.none;

  void setRole(UserRole role) {
    if (_role == role) return;
    _role = role;
    notifyListeners();
  }

  /// Hydrate từ `GET /users/me` / sau login-register.
  /// Cập nhật [UserRole] + chỉnh [SellerStatus] tối thiểu cho UI nhất quán:
  /// - BUYER/ADMIN → [SellerStatus.none] (không canSell)
  /// - SELLER + đang none → [SellerStatus.pending] (không auto-active /
  ///   không mở Rút tiền; Gian hàng sẽ hiện view chờ duyệt / intro)
  void syncAccountRoleOnly(UserRole role) {
    _role = role;
    if (role == UserRole.buyer || role == UserRole.admin) {
      _sellerStatus = SellerStatus.none;
    } else if (role == UserRole.seller && _sellerStatus == SellerStatus.none) {
      _sellerStatus = SellerStatus.pending;
    }
    notifyListeners();
  }

  void setSellerStatus(SellerStatus status) {
    if (_sellerStatus == status) return;
    _sellerStatus = status;
    notifyListeners();
  }

  /// Gửi hồ sơ đăng ký bán → chỉ đổi [SellerStatus], KHÔNG động vào [UserRole].
  void submitSellerApplication() {
    setSellerStatus(SellerStatus.pending);
  }

  /// Chỉ dùng cho bản preview: đặt nhanh combo (role + status) để review UI.
  void applyPreview(UserRole role, SellerStatus status) {
    if (_role == role && _sellerStatus == status) return;
    _role = role;
    _sellerStatus = status;
    notifyListeners();
  }
}
