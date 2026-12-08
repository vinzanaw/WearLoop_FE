import 'package:fe/pages/pembeli/detailProducts.dart';
import 'package:fe/pages/pembeli/order.dart';
import 'package:fe/pages/pembeli/profile.dart';
import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import '../../service/api.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color cocoaRose = Color(0xFF684F48);
  static const Color winterMist = Color(0xFFD6E9ED);
  static const Color silverveil = Color(0xFF93A8AD);
  static const Color creamyOat = Color(0xFFF9E7C7);

  List<dynamic> categories = [];
  List<dynamic> allProducts = [];
  Map<String, dynamic>? userData;

  bool isLoading = true;
  String? selectedCategory = 'All';
  String searchQuery = '';
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchData();
    _fetchProfile();
  }

  Future<void> _fetchData() async {
    try {
      final catResponse = await ApiServices.get("/categories");
      final prodResponse = await ApiServices.get("/products");

      if (!mounted) return;

      setState(() {
        categories = catResponse['data'] ?? [];
        allProducts = prodResponse['data']['products'] ?? [];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchProfile() async {
    try {
      final response = await ApiServices.get('/user/profile');

      if (!mounted) return;

      setState(() {
        userData = Map<String, dynamic>.from(
          response['data'] ?? {},
        );
      });
    } catch (e) {
      try {
        final localData = await ApiServices.getUserData();

        if (!mounted) return;

        setState(() {
          userData = Map<String, dynamic>.from(localData);
        });
      } catch (_) {}
    }
  }

  Future<void> _refreshHomeProfile() async {
    await _fetchProfile();
  }

  String _getCategoryName(dynamic product) {
    final category = product['category'];

    if (category is Map) {
      return category['name']?.toString() ?? 'Uncategorized';
    }

    if (category is String) return category;

    return product['categoryName']?.toString() ??
        'Uncategorized';
  }

  String _getSellerName(dynamic product) {
    return product['sellerName']?.toString() ??
        product['seller']?.toString() ??
        product['username']?.toString() ??
        'Penjual';
  }

  String _formatRupiah(dynamic price) {
    final number =
        double.tryParse(price.toString()) ?? 0.0;

    final String numberString =
        number == number.roundToDouble()
            ? number.toInt().toString()
            : number.toString();

    return 'Rp ${numberString.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  Future<void> _openProductDetail(dynamic product) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailProducts(
          product: product,
        ),
      ),
    );

    if (result == 'success_order') {
      if (mounted) {
        setState(() {
          selectedIndex = 1;
        });
      }
    }
    _fetchData(); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: cocoaRose,
                ),
              )
            : selectedIndex == 0
                ? _buildHomeContent()
                : _buildOtherPage(),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHomeContent() {
    return RefreshIndicator(
      color: cocoaRose,
      onRefresh: () async {
        await _fetchData();
        await _fetchProfile();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildSearchBar(),
            _buildHeroBanner(),
            _buildProductSection(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final imageUrl =
        userData?['imageUrl']?.toString() ?? '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "WearLoop",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: cocoaRose,
                ),
              ),
              SizedBox(height: 3),
              Text(
                "Hello, welcome back!",
                style: TextStyle(
                  fontSize: 12,
                  color: silverveil,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () async {
              await _fetchProfile();

              if (!mounted) return;

              setState(() => selectedIndex = 2);
            },
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: silverveil.withOpacity(0.5),
                ),
              ),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: creamyOat,
                backgroundImage: imageUrl.isNotEmpty
                    ? NetworkImage(imageUrl)
                    : null,
                child: imageUrl.isEmpty
                    ? const Icon(
                        Icons.person_outline,
                        color: cocoaRose,
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 10,
      ),
      child: Container(
        height: 45,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: silverveil.withOpacity(0.4),
          ),
        ),
        child: TextField(
          onChanged: (val) {
            setState(() {
              searchQuery = val.toLowerCase();
            });
          },
          decoration: InputDecoration(
            hintText: 'Search for clothes or stores...',
            hintStyle: const TextStyle(
              fontSize: 13,
              color: silverveil,
            ),
            prefixIcon: const Icon(
              Icons.search,
              color: silverveil,
              size: 20,
            ),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      setState(() => searchQuery = '');
                    },
                    icon: const Icon(
                      Icons.close,
                      color: silverveil,
                      size: 18,
                    ),
                  )
                : null,
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 15, 20, 10),
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        color: silverveil,
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: AssetImage('assets/image/prompt.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                colors: [
                  cocoaRose.withOpacity(0.85),
                  cocoaRose.withOpacity(0.2),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Crafted Comfort.\nTimeless Style.",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Discover clothes that fits your life.",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: creamyOat,
                    foregroundColor: cocoaRose,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'Shop Now',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductSection() {
    final categoryNames = [
      'All',
      ...categories.map((c) => c['name'].toString()),
    ];

    final currentCategory =
        categoryNames.contains(selectedCategory)
            ? selectedCategory!
            : 'All';

    final displayedProducts = allProducts.where((p) {
      // 1. Sembunyikan produk yang habis
      final stock = int.tryParse(p['stock']?.toString() ?? '0') ?? 0;
      final isTersedia = p['status']?.toString().toLowerCase() == 'tersedia' && stock > 0;
      
      // 2. Cek Kategori
      final matchesCategory =
          currentCategory == 'All' ||
              _getCategoryName(p) == currentCategory;

      // 3. Cek Search (Nama Produk ATAU Nama Penjual)
      final productName = p['name']?.toString().toLowerCase() ?? '';
      final sellerName = _getSellerName(p).toLowerCase();
      
      final matchesSearch = searchQuery.isEmpty ||
          productName.contains(searchQuery) ||
          sellerName.contains(searchQuery);

      return isTersedia && matchesCategory && matchesSearch;
    }).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "New",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: cocoaRose,
                ),
              ),
              _buildCategoryDropdown(
                categoryNames,
                currentCategory,
              ),
            ],
          ),
          const SizedBox(height: 15),
          displayedProducts.isEmpty
              ? const Center(
                  child: Text("Produk tidak ditemukan"),
                )
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.56, 
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                  ),
                  itemCount: displayedProducts.length,
                  itemBuilder: (context, index) =>
                      _buildProductCard(
                    displayedProducts[index],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown(
    List<String> names,
    String current,
  ) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: winterMist,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: silverveil.withOpacity(0.3),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: current,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: cocoaRose,
            size: 16,
          ),
          dropdownColor: winterMist,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: cocoaRose,
          ),
          items: names
              .map(
                (name) => DropdownMenuItem(
                  value: name,
                  child: Text(name),
                ),
              )
              .toList(),
          onChanged: (val) {
            setState(() => selectedCategory = val);
          },
        ),
      ),
    );
  }

  Widget _buildProductCard(dynamic product) {
    return GestureDetector(
      onTap: () => _openProductDetail(product),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: silverveil.withOpacity(0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: cocoaRose.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Image.network(
                  product['imageUrl'] ?? '',
                  width: double.infinity,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) {
                    return Container(
                      color: winterMist,
                      child: const Icon(
                        Icons.image_not_supported,
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: _buildCardDetails(product),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardDetails(dynamic product) {
    // Memakai fungsi bantuan _getSellerName yang sudah dibuat di atas
    final sellerName = _getSellerName(product);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 7,
            vertical: 3,
          ),
          decoration: BoxDecoration(
            color: winterMist,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _getCategoryName(product),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9,
              color: cocoaRose,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          product['name'] ?? 'Product Name',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: cocoaRose,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          product['description'] ?? '-',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 9,
            color: silverveil,
          ),
        ),
        const SizedBox(height: 4),
        
        // NAMA PENJUAL
        Row(
          children: [
            const Icon(Icons.storefront, size: 10, color: silverveil),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                sellerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9,
                  color: silverveil,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 5),
        Text(
          _formatRupiah(product['price']),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: cocoaRose,
          ),
        ),
        const SizedBox(height: 7),
        SizedBox(
          width: double.infinity,
          height: 32,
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
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtherPage() {
    if (selectedIndex == 1) {
      return const OrderHistoryPage();
    } else if (selectedIndex == 2) {
      return ProfilePembeli(
        onProfileUpdated: _refreshHomeProfile,
      );
    }

    return const SizedBox();
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            blurRadius: 20,
            color: Colors.black.withOpacity(0.1),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: GNav(
            mainAxisAlignment: MainAxisAlignment.center,
            rippleColor: winterMist,
            hoverColor: winterMist,
            gap: 8,
            activeColor: cocoaRose,
            iconSize: 24,
            padding: const EdgeInsets.symmetric(
              horizontal: 30,
              vertical: 15,
            ),
            duration: const Duration(milliseconds: 400),
            tabBackgroundColor: const Color(0xFFF5F2F1),
            color: silverveil,
            selectedIndex: selectedIndex,
            onTabChange: (index) {
              setState(() => selectedIndex = index);

              if (index == 0) {
                _fetchData(); 
                _fetchProfile();
              }
            },
            tabs: const [
              GButton(
                icon: Icons.home,
                text: 'Home',
              ),
              GButton(
                icon: Icons.shopping_bag_outlined,
                text: 'Order',
              ),
              GButton(
                icon: Icons.person_outline,
                text: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}