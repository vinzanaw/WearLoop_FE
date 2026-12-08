import 'package:flutter/material.dart';
import 'package:fe/pages/pembeli/detailProducts.dart';
import '../../service/api.dart';

class TampilanToko extends StatefulWidget {
  final int sellerId;

  const TampilanToko({
    super.key,
    required this.sellerId,
  });

  @override
  State<TampilanToko> createState() => _TampilanTokoState();
}

class _TampilanTokoState extends State<TampilanToko> {
  static const Color cocoaRose = Color(0xFF684F48);
  static const Color winterMist = Color(0xFFD6E9ED);
  static const Color silverveil = Color(0xFF93A8AD);

  Map<String, dynamic>? seller;
  List<dynamic> products = [];

  bool isLoading = true;
  String? errorMessage;
  String selectedCategory = 'Semua Kategori';

  @override
  void initState() {
    super.initState();
    _loadStore();
  }

  Future<void> _loadStore() async {
    try {
      final response = await ApiServices.getSellerStore(widget.sellerId);

      if (!mounted) return;

      final data = response['data'];

      setState(() {
        seller = Map<String, dynamic>.from(data['seller']);
        products = List<dynamic>.from(data['products'] ?? []);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  String _getCategoryName(dynamic product) {
    final category = product['category'];

    if (category is Map) {
      return category['name']?.toString() ?? 'Uncategorized';
    }

    if (category is String) return category;

    return product['categoryName']?.toString() ?? 'Uncategorized';
  }

  List<String> get _categories {
    final result = products
        .map((product) => _getCategoryName(product))
        .toSet()
        .toList();

    result.sort();

    return ['Semua Kategori', ...result];
  }

  List<dynamic> get _filteredProducts {
    final result = products.where((product) {
      // --- PERUBAHAN: FILTER PRODUK HABIS ---
      final stock = int.tryParse(product['stock']?.toString() ?? '0') ?? 0;
      final isSoldOut = stock <= 0 || product['status'] == 'Habis';
      
      if (isSoldOut) return false; // Jangan tampilkan di etalase pembeli

      if (selectedCategory == 'Semua Kategori') {
        return true;
      }

      return _getCategoryName(product) == selectedCategory;
    }).toList();

    result.sort((a, b) {
      final dateA = DateTime.tryParse(
        (a['createdAt'] ?? a['created_at'] ?? '').toString(),
      );

      final dateB = DateTime.tryParse(
        (b['createdAt'] ?? b['created_at'] ?? '').toString(),
      );

      if (dateA == null || dateB == null) return 0;

      return dateB.compareTo(dateA);
    });

    return result;
  }

  String _formatRupiah(dynamic price) {
    final number = double.tryParse(price.toString()) ?? 0;

    return 'Rp${number.toInt().toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  Future<void> _showReportDialog() async {
    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text(
            'Laporkan Penjual',
            style: TextStyle(
              color: cocoaRose,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Tuliskan alasan laporan...',
              hintStyle: const TextStyle(color: silverveil),
              filled: true,
              fillColor: winterMist.withOpacity(0.3),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Batal',
                style: TextStyle(color: silverveil),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: cocoaRose,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                final reason = controller.text.trim();

                if (reason.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Alasan laporan harus diisi'),
                    ),
                  );
                  return;
                }

                try {
                  await ApiServices.createReport(
                    reportedUserId: widget.sellerId,
                    description: reason,
                  );

                  if (!mounted) return;

                  Navigator.pop(dialogContext);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Laporan berhasil dikirim'),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal mengirim laporan: $e'),
                    ),
                  );
                }
              },
              child: const Text('Kirim Laporan'),
            ),
          ],
        );
      },
    );

    controller.dispose();
  }

  void _openProductDetail(dynamic product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailProducts(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: cocoaRose),
        ),
      );
    }

    if (errorMessage != null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: cocoaRose,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: silverveil,
                size: 40,
              ),
              const SizedBox(height: 10),
              const Text('Gagal memuat toko'),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    isLoading = true;
                    errorMessage = null;
                  });
                  _loadStore();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: cocoaRose,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSellerHeader(),
            _buildFilterSection(),
            Expanded(
              child: _filteredProducts.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada produk dari toko ini',
                        style: TextStyle(color: silverveil),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 5, 16, 20),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: 325,
                      ),
                      itemCount: _filteredProducts.length,
                      itemBuilder: (context, index) {
                        return _buildProductCard(_filteredProducts[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSellerHeader() {
    final username = seller?['username']?.toString() ?? 'Penjual';
    final imageUrl = seller?['imageUrl']?.toString();
    final isActive = seller?['status'] == 'Aktif';

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back,
              color: cocoaRose,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 30,
            backgroundColor: winterMist,
            backgroundImage: imageUrl != null && imageUrl.isNotEmpty
                ? NetworkImage(imageUrl)
                : null,
            child: imageUrl == null || imageUrl.isEmpty
                ? const Icon(
                    Icons.storefront,
                    color: cocoaRose,
                    size: 30,
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: cocoaRose,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isActive ? Colors.green : silverveil,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isActive ? 'Aktif' : 'Tidak Aktif',
                      style: const TextStyle(
                        fontSize: 12,
                        color: silverveil,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.more_vert,
              color: cocoaRose,
              size: 24,
            ),
            onSelected: (value) {
              if (value == 'report') {
                _showReportDialog();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    Icon(
                      Icons.flag_outlined,
                      color: Colors.red,
                      size: 19,
                    ),
                    SizedBox(width: 10),
                    Text('Laporkan Penjual'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Katalog Toko',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: cocoaRose,
            ),
          ),
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: silverveil.withOpacity(0.4)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedCategory,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: cocoaRose,
                  size: 18,
                ),
                style: const TextStyle(
                  color: cocoaRose,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedCategory = value;
                    });
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(dynamic product) {
    final image = product['imageUrl']?.toString() ?? '';
    final name = product['name']?.toString() ?? 'Nama Produk';
    final description = product['description']?.toString() ?? '-';
    final categoryName = _getCategoryName(product);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: silverveil.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: cocoaRose.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              color: Colors.white,
              child: image.isEmpty
                  ? const Center(
                      child: Icon(
                        Icons.image_not_supported,
                        color: silverveil,
                        size: 35,
                      ),
                    )
                  : Image.network(
                      image,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) {
                        return const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            color: silverveil,
                            size: 35,
                          ),
                        );
                      },
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: winterMist.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    categoryName,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: cocoaRose,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: cocoaRose,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: silverveil,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatRupiah(product['price']),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: cocoaRose,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: ElevatedButton(
                    onPressed: () => _openProductDetail(product),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cocoaRose,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Checkout',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}