import 'package:flutter/material.dart';
import 'package:fe/pages/penjual/detailProTokoPen.dart';
import 'package:fe/pages/penjual/addPro.dart';
import '../../service/api.dart';

class TokoPage extends StatefulWidget {
  const TokoPage({super.key});

  @override
  State<TokoPage> createState() => _TokoPageState();
}

class _TokoPageState extends State<TokoPage> {
  static const Color cocoaRose = Color(0xFF684F48);
  static const Color winterMist = Color(0xFFD6E9ED);
  static const Color silverveil = Color(0xFF93A8AD);
  static const Color creamyOat = Color(0xFFF9E7C7);

  List<dynamic> products = [];
  bool isLoading = true;
  int totalOrders = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData({bool showLoading = true}) async {
    if (showLoading && mounted) {
      setState(() => isLoading = true);
    }

    await Future.wait([
      _loadProducts(),
      _loadOrders(),
    ]);

    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _loadProducts() async {
    try {
      final response = await ApiServices.get('/products/my-products');

      if (!mounted) return;

      if (response != null && response is Map && response['success'] == true) {
        final data = response['data'];
        setState(() {
          if (data is List) {
            products = data;
          } else if (data is Map && data['products'] is List) {
            products = data['products'];
          } else {
            products = [];
          }
        });
      } else {
        setState(() => products = []);
      }
    } catch (e) {
      debugPrint('Products API Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load products')),
        );
      }
    }
  }

  Future<void> _loadOrders() async {
    try {
      final response = await ApiServices.get('/orders/seller'); 
      
      if (!mounted) return;

      if (response != null && response is Map && response['success'] == true) {
        final data = response['data'];
        if (data is List) {
          setState(() {
            totalOrders = data.length; 
          });
        }
      }
    } catch (e) {
      debugPrint('Orders API Error: $e');
    }
  }

  Future<void> addProduct() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddProductPage(),
      ),
    );

    if (!mounted) return;
    
    if (result == true) {
      await _loadDashboardData();
    }
  }

  Future<void> openProductDetail(dynamic product) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailProductsPenjual(product: product),
      ),
    );

    if (!mounted) return;
    if (result == true) {
      await _loadDashboardData(showLoading: false);
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        onPressed: addProduct,
        backgroundColor: cocoaRose,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add, size: 30),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: cocoaRose,
          onRefresh: _loadDashboardData,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'My Store',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: cocoaRose,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: winterMist,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Seller',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: cocoaRose,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16), 
                      const Text(
                        'Manage your products and monitor your orders here.',
                        style: TextStyle(
                          fontSize: 13,
                          color: silverveil,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          icon: Icons.inventory_2_outlined,
                          title: 'Total Products',
                          value: '${products.length} Products',
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: _buildSummaryCard(
                          icon: Icons.shopping_bag_outlined,
                          title: 'Total Orders',
                          value: '$totalOrders Orders', 
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'My Products',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: cocoaRose,
                        ),
                      ),
                      Text(
                        '${products.length} items',
                        style: const TextStyle(
                          fontSize: 13,
                          color: silverveil,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(color: cocoaRose),
                  ),
                )
              else if (products.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 65,
                            color: silverveil.withOpacity(0.6),
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            'No Products Yet',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: cocoaRose,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Add your first product to your store',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: silverveil,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 15, 20, 80),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final product = products[index];
                        if (product == null || product is! Map) {
                          return const SizedBox.shrink();
                        }
                        return _buildProductCard(product);
                      },
                      childCount: products.length,
                    ),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 13,
                      mainAxisSpacing: 15,
                      childAspectRatio: 0.58, 
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: winterMist,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: cocoaRose,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: cocoaRose,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: cocoaRose,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Map<dynamic, dynamic> product) {
    // --- CEK STOK UNTUK PENJUAL ---
    final stock = int.tryParse(product['stock']?.toString() ?? '0') ?? 0;
    final isSoldOut = stock <= 0 || product['status'] == 'Habis';

    return GestureDetector(
      onTap: () => openProductDetail(product),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: winterMist, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 7,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: product['imageUrl'] != null && product['imageUrl'].toString().isNotEmpty
                        ? Image.network(
                            product['imageUrl'].toString(),
                            fit: BoxFit.cover,
                            // Redupkan gambar kalau sold out
                            color: isSoldOut ? Colors.black.withOpacity(0.4) : null,
                            colorBlendMode: isSoldOut ? BlendMode.darken : null,
                            errorBuilder: (_, __, ___) => Container(
                              color: winterMist,
                              child: const Icon(Icons.image_not_supported, color: silverveil, size: 35),
                            ),
                          )
                        : Container(
                            color: winterMist,
                            child: const Icon(Icons.image_outlined, color: silverveil, size: 35),
                          ),
                  ),
                  
                  // --- BADGE SOLD OUT ---
                  if (isSoldOut)
                    Positioned.fill(
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'SOLD OUT',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ),

                  Positioned(
                    top: 9,
                    right: 9,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: creamyOat,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Manage',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: cocoaRose,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name']?.toString() ?? 'Unnamed Product',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: cocoaRose,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product['description']?.toString() ?? 'No description available',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: silverveil,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatRupiah(product['price'] ?? 0),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: cocoaRose,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 32,
                    child: ElevatedButton(
                      onPressed: () => openProductDetail(product),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: winterMist,
                        foregroundColor: cocoaRose,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'View Details',
                        style: TextStyle(
                          fontSize: 11,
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
      ),
    );
  }
}