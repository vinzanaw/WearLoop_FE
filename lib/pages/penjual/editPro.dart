
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../service/api.dart';

class EditProductPage extends StatefulWidget {
  final dynamic product;

  const EditProductPage({super.key, required this.product});

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  static const Color cocoaRose = Color(0xFF684F48);
  static const Color winterMist = Color(0xFFD6E9ED);
  static const Color silverveil = Color(0xFF93A8AD);

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();
  final noteController = TextEditingController();

  final picker = ImagePicker();

  XFile? imageFile;
  XFile? imageDetailFile;

  List<dynamic> categories = [];
  dynamic selectedCategory;

  String imageUrl = '';
  String imageDetailUrl = '';

  bool isLoading = false;
  bool isLoadingCategories = true;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    nameController.text = product['name']?.toString() ?? '';

    final oldPrice = num.tryParse(
      product['price']?.toString() ?? '',
    );

    priceController.text = oldPrice?.toInt().toString() ?? '';

    descriptionController.text =
        product['description']?.toString() ?? '';
    noteController.text = product['note']?.toString() ?? '';

    imageUrl = product['imageUrl']?.toString() ?? '';
    imageDetailUrl =
        product['imageDetailUrl']?.toString() ?? '';

    loadCategories();
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    descriptionController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> loadCategories() async {
    try {
      final response = await ApiServices.get('/categories');

      if (!mounted) return;

      final data = response['data'];
      List<dynamic> result = [];

      if (data is List) {
        result = data;
      } else if (data is Map && data['categories'] is List) {
        result = data['categories'];
      }

      final product = widget.product;
      final productCategory = product['category'];

      final currentCategoryId = (
        product['categoryId'] ??
        (productCategory is Map ? productCategory['id'] : null)
      )?.toString();

      dynamic currentCategory;

      for (final category in result) {
        if (category['id'].toString() == currentCategoryId) {
          currentCategory = category['id'];
          break;
        }
      }

      setState(() {
        categories = result;
        selectedCategory = currentCategory;
        isLoadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingCategories = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load categories: $e')),
      );
    }
  }

  Future<void> pickImage(bool isDetail) async {
    try {
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile == null || !mounted) return;

      setState(() {
        if (isDetail) {
          imageDetailFile = pickedFile;
        } else {
          imageFile = pickedFile;
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to select image: $e')),
      );
    }
  }

  Future<void> updateProduct() async {
    if (isLoading) return;

    if (nameController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty ||
        noteController.text.trim().isEmpty ||
        selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all product information'),
        ),
      );
      return;
    }

    final price = int.tryParse(priceController.text.trim());

    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Price must be a whole number greater than 0'),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final id = widget.product['id'];

      final response = await ApiServices.uploadProduct(
        endpoint: '/products/$id',
        method: 'PUT',
        data: {
          'name': nameController.text.trim(),
          'description': descriptionController.text.trim(),
          'price': price.toString(),
          'stock': '1',
          'note': noteController.text.trim(),
          'categoryId': selectedCategory.toString(),
        },
        imageFile: imageFile,
        imageDetailFile: imageDetailFile,
      );

      if (!mounted) return;

      final message = response is Map
          ? response['message']?.toString()
          : null;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message ?? 'Product updated successfully'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update product: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: cocoaRose,
        title: const Text(
          'Update Product',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: cocoaRose,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Product Photos',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: cocoaRose,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Change the main photo or product detail photo.',
            style: TextStyle(fontSize: 12, color: silverveil),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: imagePickerBox(
                  title: 'Main Photo',
                  file: imageFile,
                  oldImage: imageUrl,
                  onTap: () => pickImage(false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: imagePickerBox(
                  title: 'Detail Photo',
                  file: imageDetailFile,
                  oldImage: imageDetailUrl,
                  onTap: () => pickImage(true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          const Text(
            'Product Information',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: cocoaRose,
            ),
          ),
          const SizedBox(height: 15),
          inputField(
            label: 'Product Name',
            hint: 'Example: Flannel Shirt',
            controller: nameController,
          ),
          const SizedBox(height: 15),
          const Text(
            'Category',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: cocoaRose,
            ),
          ),
          const SizedBox(height: 8),
          if (isLoadingCategories)
            const Center(
              child: CircularProgressIndicator(color: cocoaRose),
            )
          else if (categories.isEmpty)
            const Text(
              'No categories available',
              style: TextStyle(color: Colors.red, fontSize: 12),
            )
          else
            DropdownButtonFormField<dynamic>(
              value: selectedCategory,
              isExpanded: true,
              decoration: inputDecoration('Select category'),
              items: categories.map((category) {
                return DropdownMenuItem<dynamic>(
                  value: category['id'],
                  child: Text(category['name']?.toString() ?? ''),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value;
                });
              },
            ),
          const SizedBox(height: 15),
          inputField(
            label: 'Price',
            hint: 'Example: 366000',
            controller: priceController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 15),
          const Text(
            'Stock',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: cocoaRose,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            readOnly: true,
            controller: TextEditingController(text: '1'),
            decoration: inputDecoration('Stock is fixed at 1'),
          ),
          const SizedBox(height: 15),
          inputField(
            label: 'Product Description',
            hint: 'Describe the product condition and details...',
            controller: descriptionController,
            maxLines: 4,
          ),
          const SizedBox(height: 15),
          inputField(
            label: 'Defect Notes',
            hint: 'Write down product defects. If none, write -',
            controller: noteController,
            maxLines: 3,
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: isLoading ? null : updateProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: cocoaRose,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                  : const Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget imagePickerBox({
    required String title,
    required XFile? file,
    required String oldImage,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 145,
        decoration: BoxDecoration(
          color: const Color(0xFFF8F6F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: winterMist),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: file != null
                  ? FutureBuilder<Uint8List>(
                      future: file.readAsBytes(),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              snapshot.data!,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          );
                        }

                        if (snapshot.hasError) {
                          return const Icon(
                            Icons.broken_image_outlined,
                            color: Colors.red,
                          );
                        }

                        return const Center(
                          child: CircularProgressIndicator(
                            color: cocoaRose,
                          ),
                        );
                      },
                    )
                  : oldImage.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            oldImage,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) {
                              return const Icon(
                                Icons.broken_image_outlined,
                                color: silverveil,
                              );
                            },
                          ),
                        )
                      : const Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 35,
                          color: silverveil,
                        ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                file == null ? title : 'Change $title',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: cocoaRose,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget inputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: cocoaRose,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: inputDecoration(hint),
        ),
      ],
    );
  }

  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 12,
        color: silverveil,
      ),
      filled: true,
      fillColor: const Color(0xFFF8F6F5),
      contentPadding: const EdgeInsets.all(14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: winterMist),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: winterMist),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: cocoaRose),
      ),
    );
  }
}
