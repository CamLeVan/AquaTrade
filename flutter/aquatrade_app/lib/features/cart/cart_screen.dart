import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import '../../data/models/cart_item_model.dart';
import '../orders/order_history_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _isCheckingOut = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartProvider>().loadCart();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cartProvider = context.watch<CartProvider>();
    final orderProvider = context.watch<OrderProvider>();

    final groupedItems = cartProvider.itemsBySeller;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Giỏ hàng', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: _isCheckingOut || orderProvider.isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Đang tạo đơn hàng và thanh toán...', style: TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            )
          : cartProvider.totalItemCount == 0
              ? _buildEmptyState(theme)
              : Column(
                  children: [
                    // Header với tùy chọn Chọn tất cả
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                      child: Row(
                        children: [
                          Checkbox(
                            value: cartProvider.isAllSelected,
                            onChanged: (val) {
                              cartProvider.toggleAll(val ?? false);
                            },
                          ),
                          Text(
                            'Chọn tất cả (${cartProvider.totalItemCount} sản phẩm)',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () {
                              _showDeleteConfirmDialog(context, cartProvider);
                            },
                            icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                            label: const Text('Xóa sạch'),
                            style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
                          ),
                        ],
                      ),
                    ),

                    // Danh sách sản phẩm gom theo Seller
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: groupedItems.keys.length,
                        itemBuilder: (context, index) {
                          final sellerName = groupedItems.keys.elementAt(index);
                          final items = groupedItems[sellerName]!;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Seller Header
                                  Row(
                                    children: [
                                      Icon(Icons.store_outlined, color: theme.colorScheme.primary),
                                      const SizedBox(width: 8),
                                      Text(
                                        sellerName,
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 20),

                                  // Seller's Cart Items
                                  ListView.separated(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: items.length,
                                    separatorBuilder: (_, __) => const Divider(height: 24),
                                    itemBuilder: (context, itemIdx) {
                                      final item = items[itemIdx];
                                      return _buildCartItemRow(context, item, cartProvider, theme);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Thanh toán Bottom Bar
                    _buildCheckoutBar(context, cartProvider, theme),
                  ],
                ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.shopping_cart_outlined,
                size: 80,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Giỏ hàng của bạn đang trống!',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Hãy khám phá thị trường và chọn mua những chú cá giống chất lượng tốt nhất được bảo trợ bởi AI Bioscan.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('Quay lại mua sắm ngay'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItemRow(
    BuildContext context,
    CartItemModel item,
    CartProvider cartProvider,
    ThemeData theme,
  ) {
    final subtotal = item.listing.pricePerFish * item.quantity;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Checkbox chọn sản phẩm
        Checkbox(
          value: item.isSelected,
          onChanged: (_) {
            cartProvider.toggleSelection(item.listing.id);
          },
        ),

        // Thumbnail ảnh sản phẩm
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 80,
            height: 80,
            color: Colors.grey[100],
            child: item.listing.thumbnailUrl.isNotEmpty
                ? Image.network(
                    item.listing.thumbnailUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.waves, color: Colors.blue),
                  )
                : const Icon(Icons.waves, color: Colors.blue),
          ),
        ),
        const SizedBox(width: 12),

        // Chi tiết thông tin sản phẩm
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.listing.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 4),
              Text(
                'Loài: ${item.listing.species} | Nguồn: ${item.listing.province}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),
              
              // Đơn giá
              Text(
                '₫${NumberFormat("#,###").format(item.listing.pricePerFish)} /con',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),

              // Hiển thị số lượng đã chọn cố định (Không chỉnh sửa tại giỏ hàng)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Text(
                  'Số lượng: ${item.quantity} ${item.listing.category.name == 'CA' ? 'con' : 'kg'}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.grey[800],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // Cột tiền & Xóa
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.grey[400]),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                _showItemRemoveConfirmDialog(context, cartProvider, item);
              },
            ),
            const SizedBox(height: 24),
            // Thành tiền tạm tính sản phẩm
            Text(
              '₫${NumberFormat("#,###").format(subtotal)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              'Tiền hàng',
              style: TextStyle(fontSize: 10, color: Colors.grey[500]),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCheckoutBar(
    BuildContext context,
    CartProvider cartProvider,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Đã chọn ${cartProvider.selectedItemCount} sản phẩm',
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tổng thanh toán:',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
                Text(
                  '₫${NumberFormat("#,###").format(cartProvider.totalAmount)}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 24),
            Expanded(
              child: FilledButton(
                onPressed: cartProvider.selectedItemCount == 0
                    ? null
                    : () => _triggerCheckoutFlow(context, cartProvider),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Thanh toán',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _triggerCheckoutFlow(BuildContext context, CartProvider cartProvider) {
    final userAddress = context.read<AuthProvider>().currentUser?.address ?? '';
    final formKey = GlobalKey<FormState>();
    final addressController = TextEditingController(text: userAddress);

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text('Thông tin nhận hàng'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Vui lòng kiểm tra địa chỉ nhận hàng để hoàn tất đơn đặt hàng:',
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: addressController,
                  decoration: const InputDecoration(
                    labelText: 'Địa chỉ chi tiết (Trại nuôi/Kho)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Vui lòng nhập địa chỉ giao hàng';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final deliveryAddress = addressController.text.trim();
                Navigator.pop(dialogCtx);

                setState(() => _isCheckingOut = true);
                try {
                  final orderProvider = context.read<OrderProvider>();
                  final resultOrders = await orderProvider.checkoutCart(
                    selectedItems: cartProvider.selectedItems,
                    shippingAddress: deliveryAddress,
                  );

                  await cartProvider.clearSelected();

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Thanh toán thành công ${resultOrders.length} đơn hàng!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OrderHistoryScreen(),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Thanh toán thất bại: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } finally {
                  if (mounted) {
                    setState(() => _isCheckingOut = false);
                  }
                }
              },
              child: const Text('Xác nhận đặt hàng'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmDialog(BuildContext context, CartProvider cartProvider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa sạch giỏ hàng?'),
        content: const Text('Bạn có chắc chắn muốn xóa toàn bộ sản phẩm khỏi giỏ hàng không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          FilledButton(
            onPressed: () {
              cartProvider.clearCart();
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa tất cả'),
          ),
        ],
      ),
    );
  }

  void _showItemRemoveConfirmDialog(
    BuildContext context,
    CartProvider cartProvider,
    CartItemModel item,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa sản phẩm?'),
        content: Text('Bạn có muốn xóa "${item.listing.title}" khỏi giỏ hàng?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          FilledButton(
            onPressed: () {
              cartProvider.removeFromCart(item.listing.id);
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}
