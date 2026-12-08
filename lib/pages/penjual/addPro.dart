import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../service/api.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  static const Color cocoaRose = Color(0xFF684F48);
  static const Color winterMist = Color(0xFFD6E9ED);
  static const Color silverveil = Color(0xFF93A8AD);
  static const Color creamyOat = Color(0xFFF9E7C7);

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController(text: '1'); // Default '1'
  final descriptionController = TextEditingController();
  final noteController = TextEditingController();

  final picker = ImagePicker();

  XFile? imageFile;
  XFile? imageDetailFile;

  List<dynamic> categories = [];
  dynamic selectedCategory;

  bool isLoading = false;
  bool isLoadingCategories = true;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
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

      setState(() {
        categories = result;
        isLoadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoadingCategories = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil kategori: $e')),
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
        SnackBar(content: Text('Gagal memilih foto: $e')),
      );
    }
  }

  Future<void> submitProduct() async {
    if (isLoading) return;

    if (nameController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty ||
        noteController.text.trim().isEmpty ||
        selectedCategory == null ||
        imageFile == null ||
        imageDetailFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi semua data dan foto produk terlebih dahulu'),
        ),
      );
      return;
    }

    final price = int.tryParse(priceController.text.trim());
    final stock = int.tryParse(stockController.text.trim());

    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harga harus lebih dari 0')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await ApiServices.uploadProduct(
        endpoint: '/products',
        method: 'POST',
        data: {
          'name': nameController.text.trim(),
          'description': descriptionController.text.trim(),
          'price': price.toString(),
          'stock': stock.toString(),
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
          content: Text(message ?? 'Produk berhasil ditambahkan'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menambahkan produk: $e'),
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
          'Tambah Produk',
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
            'Foto Produk',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: cocoaRose,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tambahkan foto utama dan foto detail produk.',
            style: TextStyle(fontSize: 12, color: silverveil),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: imagePickerBox(
                  title: 'Foto Utama',
                  file: imageFile,
                  onTap: () => pickImage(false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: imagePickerBox(
                  title: 'Foto Detail',
                  file: imageDetailFile,
                  onTap: () => pickImage(true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          const Text(
            'Informasi Produk',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: cocoaRose,
            ),
          ),
          const SizedBox(height: 15),
          inputField(
            label: 'Nama Produk',
            hint: 'Contoh: Kemeja Flanel',
            controller: nameController,
          ),
          const SizedBox(height: 15),
          const Text(
            'Kategori',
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
              'Kategori belum tersedia',
              style: TextStyle(color: Colors.red, fontSize: 12),
            )
          else
            DropdownButtonFormField<dynamic>(
              value: selectedCategory,
              isExpanded: true,
              decoration: inputDecoration('Pilih kategori'),
              items: categories.map((category) {
                return DropdownMenuItem<dynamic>(
                  value: category['id'],
                  child: Text(category['name']?.toString() ?? ''),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => selectedCategory = value);
              },
            ),
          const SizedBox(height: 15),
          inputField(
            label: 'Harga',
            hint: 'Contoh: 50000',
            controller: priceController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 15),
          
          // --- STOK DIKUNCI DI SINI ---
          inputField(
            label: 'Stok',
            hint: '1',
            controller: stockController,
            readOnly: true, // Membuat kolom tidak bisa diklik/diketik
          ),
          // -----------------------------

          const SizedBox(height: 15),
          inputField(
            label: 'Deskripsi Produk',
            hint: 'Jelaskan kondisi dan detail produk...',
            controller: descriptionController,
            maxLines: 4,
          ),
          const SizedBox(height: 15),
          inputField(
            label: 'Catatan Minus',
            hint: 'Tuliskan kekurangan produk. Jika tidak ada, tulis -',
            controller: noteController,
            maxLines: 3,
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: isLoading ? null : submitProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: cocoaRose,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Tambah Produk',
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
            if (file != null)
              Expanded(
                child: FutureBuilder<Uint8List>(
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
                      child: CircularProgressIndicator(color: cocoaRose),
                    );
                  },
                ),
              )
            else
              const Icon(
                Icons.add_photo_alternate_outlined,
                size: 35,
                color: silverveil,
              ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                file == null ? title : 'Ganti $title',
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

  // --- FUNGSI INPUT FIELD DENGAN PARAMETER READONLY ---
  Widget inputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false, // Parameter baru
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
          readOnly: readOnly, // Terapkan parameter
          style: TextStyle(
            color: readOnly ? Colors.grey[600] : Colors.black87, // Warna teks agak pudar jika dikunci
          ),
          decoration: inputDecoration(hint).copyWith(
            fillColor: readOnly ? Colors.grey[200] : const Color(0xFFF8F6F5), // Warna background agak abu-abu
          ),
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