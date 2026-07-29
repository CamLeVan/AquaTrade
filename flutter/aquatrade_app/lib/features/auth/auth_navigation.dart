import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../shared_providers/role_provider.dart';

/// Điều hướng sau login/register thành công.
///
/// Cả Buyer lẫn Seller đều vào [AppRoutes.home].
/// Phân biệt role trên Dashboard qua [RoleProvider.showSellerDashboard]
/// (bento / copy Seller vs Buyer) — không tách route riêng.
void goPostAuthHome(BuildContext context, RoleProvider roles) {
  // [roles] giữ tham số để sau này có thể mở rộng (VD Admin → console).
  context.go(AppRoutes.home);
}
