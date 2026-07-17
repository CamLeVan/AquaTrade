import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/listing_provider.dart';
import '../../data/models/listing_model.dart';
import '../../data/repositories/file_repository.dart';
import '../../data/services/remote/api_service.dart'; // Tuỳ vào cách bạn khởi tạo FileRepository

class CreateListingScreen extends StatefulWidget {
  const CreateListingScreen({super.key});

  @override
  State<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends State<CreateListingScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _useAI = true;
  String? _uploadedImageUrl;
  bool _isUploading = false;
  
  // Controllers
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _descriptionController = TextEditingController();

  Future<void> _pickAndUploadImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      setState(() => _isUploading = true);
      try {
        // Tạm khởi tạo FileRepository từ API Service toàn cục (Bạn có thể inject thông qua GetIt/Provider)
        final apiService = ApiService(); 
        final fileRepo = FileRepository(apiService);
        
        final url = await fileRepo.uploadFile(image.path);
        setState(() {
          _uploadedImageUrl = url;
        });
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi upload: $e')));
      } finally {
        setState(() => _isUploading = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text('Đăng bán sản phẩm', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Upload
              GestureDetector(
                onTap: _pickAndUploadImage,
                child: Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.05),
                    border: Border.all(color: primaryColor.withOpacity(0.3), style: BorderStyle.solid),
                    borderRadius: BorderRadius.circular(16),
                    image: _uploadedImageUrl != null
                        ? DecorationImage(image: NetworkImage(_uploadedImageUrl!), fit: BoxFit.cover)
                        : null,
                  ),
                  child: _isUploading
                      ? const Center(child: CircularProgressIndicator())
                      : _uploadedImageUrl == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo, color: primaryColor, size: 32),
                                const SizedBox(height: 8),
                                Text('Thêm ảnh/video', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                                Text('(Tối đa 5)', style: TextStyle(color: primaryColor.withOpacity(0.8), fontSize: 12)),
                              ],
                            )
                          : const SizedBox(),
                ),
              ),
              const SizedBox(height: 24),

              // Form Fields
              _buildTextField('Tên sản phẩm', 'Nhập tên sản phẩm của bạn', controller: _titleController),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Danh mục',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: ['Thủy sản', 'Hải sản', 'Cá giống', 'Khác'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) {},
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(child: _buildTextField('Giá bán (VNĐ)', 'Ví dụ: 100000', keyboardType: TextInputType.number, controller: _priceController)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildTextField('Số lượng', 'Ví dụ: 100', keyboardType: TextInputType.number, controller: _quantityController)),
                ],
              ),
              const SizedBox(height: 16),

              _buildTextField('Mô tả chi tiết', 'Nhập mô tả cho sản phẩm', maxLines: 4, controller: _descriptionController),
              const SizedBox(height: 24),

              // AI Verification Toggle
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: primaryColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome, color: primaryColor),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sử dụng AI phân tích chất lượng', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text('Giúp tăng 30% tỷ lệ chốt đơn', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    Switch(
                      value: _useAI,
                      onChanged: (v) => setState(() => _useAI = v),
                      activeColor: primaryColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Fee
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Phí dịch vụ AquaTrade (2%):', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w600)),
                    Text('Tự động tính', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                final listing = ListingModel(
                  id: '',
                  title: _titleController.text,
                  description: _descriptionController.text,
                  pricePerFish: double.tryParse(_priceController.text) ?? 0,
                  availableQuantity: int.tryParse(_quantityController.text) ?? 0,
                  thumbnailUrl: _uploadedImageUrl,
                  status: ListingStatus.ACTIVE,
                  createdAt: DateTime.now(),
                  sellerId: 'me',
                );
                
                await context.read<ListingProvider>().createListing(listing);
                if (mounted) {
                  Navigator.pop(context);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('Đăng bán', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String hint, {int maxLines = 1, TextInputType? keyboardType, TextEditingController? controller}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}
