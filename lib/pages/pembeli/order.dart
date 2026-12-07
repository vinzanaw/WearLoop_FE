
  import 'package:flutter/material.dart';
  import '../../service/api.dart';
  import 'detailProducts.dart';

  class OrderHistoryPage extends StatefulWidget {
    const OrderHistoryPage({super.key});

    @override
    State<OrderHistoryPage> createState() => _OrderHistoryPageState();
  }

  class _OrderHistoryPageState extends State<OrderHistoryPage> with SingleTickerProviderStateMixin {
    static const Color cocoaRose = Color(0xFF684F48);
    static const Color winterMist = Color(0xFFD6E9ED);
    static const Color silverveil = Color(0xFF93A8AD);

    late TabController _tabController;
    List<dynamic> orders = [];
    bool isLoading = true;

    @override
    void initState() {
      super.initState();
      _tabController = TabController(length: 3, vsync: this);
      _fetchOrders();
    }

    @override
    void dispose() {
      _tabController.dispose();
      super.dispose();
    }

    Future<void> _fetchOrders() async {
      try {
        final response = await ApiServices.get("/orders/my-orders");
        if (mounted) {
          setState(() {
            orders = response['data'] ?? [];
            isLoading = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => isLoading = false);
          _showError("Gagal mengambil pesanan: $e");
        }
      }
    }

    String _formatRupiah(dynamic price) {
      final number = double.tryParse(price.toString()) ?? 0.0;
      final String numberString = number == number.roundToDouble()
          ? number.toInt().toString()
          : number.toString();

      return 'Rp ${numberString.replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (match) => '${match[1]}.',
      )}';
    }

    Future<void> _batalkanPesanan(int id) async {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text('Batalkan Pesanan?', style: TextStyle(color: cocoaRose)),
          content: const Text('Produk akan dikembalikan ke katalog toko.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tidak', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                try {
                  await ApiServices.patch("/orders/$id/cancel", {});
                  await _fetchOrders();
                  if (mounted) _showSuccess("Pesanan dibatalkan");
                } catch (e) {
                  if (mounted) _showError("Gagal membatalkan: $e");
                }
              },
              child: const Text(
                'Ya, Batalkan',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    }

    Future<void> _terimaPesanan(int id) async {
      try {
        await ApiServices.patch("/orders/$id/complete", {});
        await _fetchOrders();
        if (mounted) _showSuccess("Pesanan telah diterima!");
      } catch (e) {
        if (mounted) _showError("Gagal konfirmasi pesanan: $e");
      }
    }

    void _showError(String msg) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.red),
      );
    }

    void _showSuccess(String msg) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.green),
      );
    }

    void _bukaDetailProduk(dynamic order) {
      final mappedProduct = {
        'id': order['productId'],
        'name': order['productName'],
        'description': order['productDescription'] ?? '-',
        'price': order['productPrice'],
        'note': order['productNote'] ?? '-',
        'status': order['productStatus'] ?? 'Habis',
        'imageUrl': order['productImage'],
        'seller': order['sellerName'],
      };

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DetailProducts(product: mappedProduct),
        ),
      );
    }

    @override
    Widget build(BuildContext context) {
      final activeOrders = orders.where((o) =>
          o['status'] == 'Menunggu' ||
          o['status'] == 'Diproses' ||
          o['status'] == 'Dikirim').toList();

      final completedOrders =
          orders.where((o) => o['status'] == 'Selesai').toList();

      final cancelledOrders =
          orders.where((o) => o['status'] == 'Dibatalkan').toList();

      return Scaffold(
        backgroundColor: const Color(0xFFFAF9F8),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: cocoaRose,
          title: const Text(
            'Pesanan Saya',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          centerTitle: true,
          bottom: TabBar(
            controller: _tabController,
            labelColor: cocoaRose,
            unselectedLabelColor: silverveil,
            indicatorColor: cocoaRose,
            indicatorWeight: 3,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
            tabs: const [
              Tab(text: 'Aktif'),
              Tab(text: 'Selesai'),
              Tab(text: 'Dibatalkan'),
            ],
          ),
        ),
        body: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: cocoaRose),
              )
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildOrderList(activeOrders),
                  _buildOrderList(completedOrders),
                  _buildOrderList(cancelledOrders),
                ],
              ),
      );
    }

    Widget _buildOrderList(List<dynamic> listOrders) {
      return RefreshIndicator(
        color: cocoaRose,
        onRefresh: _fetchOrders,
        child: listOrders.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 200),
                  Center(
                    child: Text(
                      "Tidak ada pesanan di sini.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              )
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(15),
                itemCount: listOrders.length,
                itemBuilder: (context, index) {
                  return _buildOrderCard(listOrders[index]);
                },
              ),
      );
    }

    Widget _buildOrderCard(dynamic order) {
      final status = order['status']?.toString() ?? 'Menunggu';
      final isMenunggu = status == 'Menunggu';
      final isDiproses = status == 'Diproses';
      final isDikirim = status == 'Dikirim';
      final isSelesai = status == 'Selesai';
      final isBatal = status == 'Dibatalkan';

      Color statusColor = Colors.orange;
      if (isMenunggu) statusColor = Colors.orange;
      if (isDiproses) statusColor = Colors.blue;
      if (isDikirim) statusColor = Colors.blueAccent;
      if (isSelesai) statusColor = Colors.green;
      if (isBatal) statusColor = Colors.red;

      final productName = order['productName'] ?? 'Nama Produk';
      final productImage = order['productImage'] ?? '';
      final sellerName = order['sellerName'] ?? 'Toko WearLoop';

      final hasCourier = order['shippingMethod'] == 'GoSend' &&
          order['courierName'] != null &&
          order['courierName'].toString().isNotEmpty;

      return Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Order ID: #${order['id']}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 25),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.withOpacity(0.2)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: productImage.toString().isNotEmpty
                        ? Image.network(
                            productImage,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _buildImagePlaceholder(),
                          )
                        : _buildImagePlaceholder(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        productName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.storefront,
                            size: 14,
                            color: silverveil,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            sellerName,
                            style: const TextStyle(
                              fontSize: 11,
                              color: silverveil,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        order['shippingMethod'] == 'GoSend'
                            ? 'Diantar (GoSend)'
                            : 'Ambil di Toko',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                      Text(
                        "${order['paymentMethod']} (${order['paymentStatus']})",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (hasCourier) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: winterMist.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: winterMist),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.delivery_dining,
                          color: cocoaRose,
                          size: 18,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Informasi Kurir',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: cocoaRose,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Nama Kurir: ${order['courierName']}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Plat Nomor: ${order['courierPlate'] ?? '-'}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'No HP Kurir: ${order['courierPhone'] ?? '-'}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Total Belanja",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  _formatRupiah(order['totalPrice']),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: cocoaRose,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            if (isMenunggu)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _batalkanPesanan(order['id']),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text(
                    'Batalkan Pesanan',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )
            else if (isDiproses || isDikirim)
              Row(
                children: [
                  if (isDiproses) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _batalkanPesanan(order['id']),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: const Text(
                          'Batalkan',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _bukaDetailProduk(order),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cocoaRose,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: const Text(
                        'Lihat Detail',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  if (isDikirim) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _terimaPesanan(order['id']),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: const Text(
                          'Terima',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _bukaDetailProduk(order),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cocoaRose,
                    side: const BorderSide(color: cocoaRose),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text(
                    'Lihat Detail Produk',
                    style: TextStyle(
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

    Widget _buildImagePlaceholder() {
      return Container(
        width: 70,
        height: 70,
        color: winterMist,
        child: const Icon(
          Icons.image_not_supported,
          color: silverveil,
        ),
      );
    }
  }
