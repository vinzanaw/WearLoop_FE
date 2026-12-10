import 'package:fe/pages/pembeli/tampilanTokoPen.dart';
import 'package:flutter/material.dart';
import 'checkout.dart';

class DetailProducts extends StatefulWidget {
  final dynamic product;

  const DetailProducts({super.key, required this.product});

  @override
  State<DetailProducts> createState() => _DetailProductsState();
}

class _DetailProductsState extends State<DetailProducts> {
  final Color cocoaRose = const Color(0xFF684F48);

  int _currentImageIndex = 0;
  final PageController _pageController = PageController();
  List<String> _images = [];

  @override
  void initState() {
    super.initState();

    debugPrint('========== DATA DETAIL PRODUK ==========');
    debugPrint('${widget.product}');
    debugPrint('sellerId: ${widget.product['sellerId']}');
    debugPrint('userId: ${widget.product['userId']}');
    debugPrint('user_id: ${widget.product['user_id']}');
    debugPrint('seller_id: ${widget.product['seller_id']}');
    debugPrint('========================================');

    final imgFull = widget.product['imageUrl']?.toString() ?? '';
    final imgDetail = widget.product['imageDetailUrl']?.toString() ?? '';
    _images = [imgFull, imgDetail].where((url) => url.isNotEmpty).toList();
    if (_images.isEmpty) _images = [''];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String formatRupiah(dynamic price) {
    final number = double.tryParse(price.toString()) ?? 0.0;
    final String numberString = number == number.roundToDouble()
        ? number.toInt().toString()
        : number.toString();
    return 'Rp ${numberString.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  void _openSellerStore() {
    final rawSellerId = widget.product['sellerId'] ??
        widget.product['userId'] ??
        widget.product['user_id'] ??
        widget.product['seller_id'];

    final sellerId = int.tryParse(rawSellerId?.toString() ?? '');

    if (sellerId == null) {
      debugPrint('Data produk: ${widget.product}');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID penjual tidak ditemukan dari data produk'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TampilanToko(sellerId: sellerId),
      ),
    );
  }

  void _showFullImage(String imageUrl) {
    if (imageUrl.isEmpty) return;
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  color: Colors.black.withOpacity(0.9),
                  child: InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 4.0,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 20,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final bool available =
        product['status']?.toString().toLowerCase() == 'tersedia';
    final double originalPrice =
        double.tryParse(product['price'].toString()) ?? 0.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildImageSlider(),
            Transform.translate(
              offset: const Offset(0, -30),
              child: _buildWhiteSheet(product, available, originalPrice),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(available),
    );
  }

  Widget _buildImageSlider() {
    return SizedBox(
      height: 400,
      width: double.infinity,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _images.length,
            onPageChanged: (index) =>
                setState(() => _currentImageIndex = index),
            itemBuilder: (context, index) {
              final url = _images[index];
              return url.isNotEmpty
                  ? GestureDetector(
                      onTap: () => _showFullImage(url),
                      child: Image.network(
                        url,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.image_not_supported,
                        size: 50,
                        color: Colors.grey,
                      ),
                    );
            },
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 18,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          if (_images.length > 1)
            Positioned(
              bottom: 40,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_currentImageIndex + 1}/${_images.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWhiteSheet(
    dynamic product,
    bool available,
    double originalPrice,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(25, 30, 25, 40),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'New Season',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            product['name']?.toString() ?? 'Nama Produk',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Description:',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            product['description']?.toString() ?? 'Tidak ada deskripsi.',
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Harga:',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            formatRupiah(originalPrice),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Catatan Minus:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product['note']?.toString() ?? '-',
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Informasi Produk',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _buildInfoRow('Stok', '1 item'),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Status',
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              Text(
                available ? 'Tersedia' : 'Habis',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: available ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          const Text(
            'Informasi Penjual',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          _buildSellerCard(product),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildSellerCard(dynamic product) {
    final sellerName = product['seller']?.toString() ?? 'Penjual';
    final sellerImage = product['sellerImage']?.toString() ?? '';

    return InkWell(
      onTap: _openSellerStore,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F8F8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: cocoaRose,
              backgroundImage:
                  sellerImage.isNotEmpty ? NetworkImage(sellerImage) : null,
              child: sellerImage.isEmpty
                  ? const Icon(Icons.person, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                sellerName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(bool available) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SizedBox(
        height: 52,
        child: ElevatedButton(
          onPressed: available
              ? () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          CheckoutPage(product: widget.product),
                    ),
                  );
                  if (mounted) Navigator.pop(context);
                }
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: available ? cocoaRose : Colors.grey.shade400,
            disabledBackgroundColor: Colors.grey.shade400,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            elevation: 0,
          ),
          child: Text(
            available ? 'Checkout' : 'Habis',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}