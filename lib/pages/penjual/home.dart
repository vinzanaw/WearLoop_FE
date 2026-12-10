import 'package:fe/pages/penjual/homeDetail.dart';
import 'package:fe/pages/penjual/order.dart';
import 'package:fe/pages/penjual/toko.dart';
import 'package:fe/pages/penjual/profile.dart';
import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import '../../service/api.dart';

class HomePenjual extends StatefulWidget {
  const HomePenjual({super.key});

  @override
  State<HomePenjual> createState() => _HomePenjualState();
}

class _HomePenjualState extends State<HomePenjual> {
  static const Color cocoaRose = Color(0xFF684F48);
  static const Color winterMist = Color(0xFFD6E9ED);
  static const Color silverveil = Color(0xFF93A8AD);
  static const Color creamyOat = Color(0xFFF9E7C7);

  List<dynamic> categories = [];
  List<dynamic> allProducts = [];
  List<dynamic> myProducts = [];

  String? profileImageUrl;

  bool isLoading = true;
  String? selectedCategory = 'All';
  String searchQuery = '';
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData({bool showLoading = true}) async {
    if (showLoading && mounted) {
      setState(() => isLoading = true);
    }

    try {
      final catResponse = await ApiServices.get('/categories');
      final prodResponse = await ApiServices.get('/products');
      final myResponse = await ApiServices.get('/products/my-products');

      if (!mounted) return;

      final categoryData = catResponse['data'];
      final productData = prodResponse['data'];
      final myData = myResponse['data'];

      final publicProducts = _extractProducts(productData);
      final ownProducts = _extractProducts(myData);

      final combinedProducts = List<dynamic>.from(publicProducts);
      for (final ownProduct in ownProducts) {
        final ownId = ownProduct['id']?.toString();
        final alreadyExists = combinedProducts.any(
          (item) => item['id']?.toString() == ownId,
        );
        if (!alreadyExists) {
          combinedProducts.insert(0, ownProduct);
        }
      }

      setState(() {
        categories = categoryData is List ? categoryData : [];
        allProducts = combinedProducts;
        myProducts = ownProducts;
        isLoading = false;
      });

      _fetchProfilePicture();
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load data: $e')),
      );
    }
  }

  Future<void> _fetchProfilePicture() async {
    try {
      final response = await ApiServices.get('/user/profile');
      if (mounted &&
          response != null &&
          response is Map &&
          response['success'] == true) {
        final img = response['data']['imageUrl']?.toString();
        if (img != null && img.isNotEmpty) {
          setState(() => profileImageUrl = img);
        }
      }
    } catch (e) {
      final localData = await ApiServices.getUserData();
      if (mounted && localData['imageUrl'] != null) {
        setState(() => profileImageUrl = localData['imageUrl'].toString());
      }
    }
  }

  List<dynamic> _extractProducts(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      final products = data['products'];
      if (products is List) return products;
    }
    return [];
  }

  void _changeTab(int index) {
    setState(() => selectedIndex = index);
    if (index == 0) {
      loadData(showLoading: false);
    }
  }

  String getCategoryName(dynamic product) {
    final category = product['category'];
    if (category is Map) {
      return category['name']?.toString() ?? 'Uncategorized';
    }
    if (category is String) return category;
    return product['categoryName']?.toString() ?? 'Uncategorized';
  }

  String getSellerName(dynamic product) {
    final seller = product['seller'];
    if (seller == null || seller.toString().trim().isEmpty) {
      return '-';
    }
    return seller.toString();
  }

  bool isMyProduct(dynamic product) {
    final productId = product['id']?.toString();
    return myProducts.any(
      (myProduct) => myProduct['id']?.toString() == productId,
    );
  }

  String formatRupiah(dynamic price) {
    final number = double.tryParse(price.toString()) ?? 0;
    final numberString = number == number.roundToDouble()
        ? number.toInt().toString()
        : number.toString();

    return 'Rp ${numberString.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  List<dynamic> get filteredProducts {
    final categoryNames = [
      'All',
      ...categories.map((c) => c['name'].toString()),
    ];

    final currentCategory = categoryNames.contains(selectedCategory)
        ? selectedCategory!
        : 'All';

    return allProducts.where((product) {
      final status =
          product['status']?.toString().toLowerCase() ?? 'tersedia';
      final stock = int.tryParse(product['stock']?.toString() ?? '0') ?? 0;

      final isTersedia = status == 'tersedia' && stock > 0;

      final name = product['name']?.toString().toLowerCase() ?? '';
      final category = getCategoryName(product).toLowerCase();
      final seller = getSellerName(product).toLowerCase();

      final matchesSearch = searchQuery.isEmpty ||
          name.contains(searchQuery) ||
          category.contains(searchQuery) ||
          seller.contains(searchQuery);

      final matchesCategory = currentCategory == 'All' ||
          getCategoryName(product) == currentCategory;

      return isTersedia && matchesSearch && matchesCategory;
    }).toList();
  }

  void openProductDetail(dynamic product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailProductsHomePenjual(
          product: product,
          isOwnProduct: isMyProduct(product),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: cocoaRose),
              )
            : IndexedStack(
                index: selectedIndex,
                children: [
                  homeContent(),
                  const TokoPage(),
                  const OrderMasukPenjual(),
                  const ProfilePenjual(),
                ],
              ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget homeContent() {
    return RefreshIndicator(
      color: cocoaRose,
      onRefresh: () => loadData(showLoading: false),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildHeader(),
          _buildSearchBar(),
          _buildHeroBanner(),
          _buildProductSection(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WearLoop',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: cocoaRose,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Hello, welcome back!',
                style: TextStyle(
                  fontSize: 12,
                  color: silverveil,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                selectedIndex = selectedIndex == 3 ? 0 : 3;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: silverveil.withOpacity(0.5),
                  width: 1.5,
                ),
              ),
              child: CircleAvatar(
                radius: 19,
                backgroundColor: winterMist,
                backgroundImage:
                    profileImageUrl != null && profileImageUrl!.isNotEmpty
                        ? NetworkImage(profileImageUrl!)
                        : null,
                child: profileImageUrl == null || profileImageUrl!.isEmpty
                    ? const Icon(Icons.person_outline, color: cocoaRose)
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        height: 45,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: silverveil.withOpacity(0.4)),
        ),
        child: TextField(
          onChanged: (value) {
            setState(() {
              searchQuery = value.toLowerCase();
            });
          },
          decoration: InputDecoration(
            hintText: 'Search for clothes or stores...',
            hintStyle: const TextStyle(fontSize: 13, color: silverveil),
            prefixIcon: const Icon(Icons.search, color: silverveil, size: 20),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      setState(() => searchQuery = '');
                    },
                    icon: const Icon(Icons.close, color: silverveil, size: 18),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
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
                  'Crafted Comfort.\nTimeless Style.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Discover clothes that fit your life.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: () => _changeTab(1),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: creamyOat,
                    foregroundColor: cocoaRose,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('My Store', style: TextStyle(fontSize: 12)),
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

    final currentCategory = categoryNames.contains(selectedCategory)
        ? selectedCategory!
        : 'All';

    final displayedProducts = filteredProducts;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'New Arrivals',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: cocoaRose,
                ),
              ),
              _buildCategoryDropdown(categoryNames, currentCategory),
            ],
          ),
          const SizedBox(height: 15),
          displayedProducts.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: Text(
                      'No products found',
                      style: TextStyle(fontSize: 12, color: silverveil),
                    ),
                  ),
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
                  itemBuilder: (context, index) {
                    return productCard(displayedProducts[index]);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown(List<String> names, String current) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: winterMist,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: silverveil.withOpacity(0.3)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: current,
          icon: const Icon(Icons.keyboard_arrow_down, color: cocoaRose, size: 16),
          dropdownColor: winterMist,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: cocoaRose,
          ),
          items: names.map((name) {
            return DropdownMenuItem(value: name, child: Text(name));
          }).toList(),
          onChanged: (value) {
            setState(() => selectedCategory = value);
          },
        ),
      ),
    );
  }

  Widget productCard(dynamic product) {
    final image = product['imageUrl']?.toString() ?? '';
    final description = product['description']?.toString().trim() ?? '';
    final bool isOwn = isMyProduct(product);

    return GestureDetector(
      onTap: () => openProductDetail(product),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: silverveil.withOpacity(0.2)),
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
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: image.isNotEmpty
                    ? Image.network(
                        image,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        errorBuilder: (_, __, ___) {
                          return Container(
                            color: winterMist,
                            child: const Icon(Icons.image_not_supported),
                          );
                        },
                      )
                    : Container(
                        color: winterMist,
                        child: const Icon(Icons.image_outlined),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: winterMist,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      getCategoryName(product),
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
                    product['name']?.toString() ?? 'Product Name',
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
                    getSellerName(product),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9, color: silverveil),
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        height: 1.25,
                        color: silverveil,
                      ),
                    ),
                  ],
                  const SizedBox(height: 5),
                  Text(
                    formatRupiah(product['price']),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: cocoaRose,
                    ),
                  ),
                  const SizedBox(height: 7),
                  SizedBox(
                    width: double.infinity,
                    height: 34,
                    child: ElevatedButton(
                      onPressed: () => openProductDetail(product),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isOwn ? Colors.white : cocoaRose,
                        foregroundColor: isOwn ? cocoaRose : Colors.white,
                        elevation: 0,
                        side: isOwn
                            ? const BorderSide(color: cocoaRose, width: 1)
                            : BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        isOwn ? 'Your Product' : 'View Details',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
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

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: cocoaRose.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: GNav(
            selectedIndex: selectedIndex,
            onTabChange: (index) {
              _changeTab(index);
            },
            gap: 8,
            color: silverveil,
            activeColor: cocoaRose,
            tabBackgroundColor: winterMist,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            tabs: const [
              GButton(icon: Icons.home_outlined, text: 'Home'),
              GButton(icon: Icons.store_outlined, text: 'Store'),
              GButton(icon: Icons.receipt_long_outlined, text: 'Orders'),
              GButton(icon: Icons.person_outline, text: 'Profile'),
            ],
          ),
        ),
      ),
    );
  }
}