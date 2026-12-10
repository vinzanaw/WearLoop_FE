import 'package:flutter/material.dart';
import '../../service/api.dart';

class OrderMasukPenjual extends StatefulWidget {
  const OrderMasukPenjual({super.key});

  @override
  State<OrderMasukPenjual> createState() => _OrderMasukPenjualState();
}

class _OrderMasukPenjualState extends State<OrderMasukPenjual> {
  static const Color cocoaRose = Color(0xFF684F48);
  static const Color winterMist = Color(0xFFD6E9ED);
  static const Color silverveil = Color(0xFF93A8AD);

  List<dynamic> orders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    try {
      final response = await ApiServices.get("/orders/seller");
      if (mounted) {
        final List<dynamic> rawOrders = response['data'] ?? [];

        final activeOrders = rawOrders.where((o) {
          final status =
              o['status']?.toString().trim().toLowerCase() ?? '';
          return status == 'menunggu' ||
              status == 'diproses' ||
              status == 'dikirim';
        }).toList();

        setState(() {
          orders = activeOrders;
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
    final number = double.tryParse(price.toString()) ?? 0;
    final numberString = number == number.roundToDouble()
        ? number.toInt().toString()
        : number.toString();

    return 'Rp ${numberString.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  void _showCourierDialog(dynamic order) {
    final nameController = TextEditingController(
      text: order['courierName']?.toString() ?? '',
    );
    final phoneController = TextEditingController(
      text: order['courierPhone']?.toString() ?? '',
    );
    final plateController = TextEditingController(
      text: order['courierPlate']?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        title: const Text(
          'Data Kurir',
          style: TextStyle(
            color: cocoaRose,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Kurir',
                  prefixIcon: Icon(Icons.person, color: silverveil),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: plateController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Plat Nomor Kendaraan',
                  prefixIcon: Icon(Icons.two_wheeler, color: silverveil),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor HP Kurir',
                  prefixIcon: Icon(Icons.phone, color: silverveil),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty ||
                  plateController.text.trim().isEmpty ||
                  phoneController.text.trim().isEmpty) {
                _showError("Semua data kurir wajib diisi!");
                return;
              }

              Navigator.pop(dialogContext);

              await _saveCourier(
                order['id'],
                courierName: nameController.text.trim(),
                courierPlate: plateController.text.trim().toUpperCase(),
                courierPhone: phoneController.text.trim(),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: cocoaRose,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveCourier(
    int id, {
    required String courierName,
    required String courierPlate,
    required String courierPhone,
  }) async {
    try {
      await ApiServices.patch("/orders/$id/courier", {
        "courierName": courierName,
        "courierPlate": courierPlate,
        "courierPhone": courierPhone,
      });

      await _fetchOrders();

      if (mounted) {
        _showSuccess("Data kurir berhasil disimpan!");
      }
    } catch (e) {
      if (mounted) {
        _showError("Gagal menyimpan data kurir: $e");
      }
    }
  }

  void _showUpdateStatusDialog(dynamic order) {
    final currentStatus = order['status']?.toString() ?? 'Menunggu';
    final isGoSend = order['shippingMethod'] == 'GoSend';

    List<String> statusOptions = [];

    if (currentStatus == 'Menunggu') {
      statusOptions = ['Diproses', 'Dibatalkan'];
    } else if (currentStatus == 'Diproses') {
      statusOptions = ['Dikirim', 'Dibatalkan'];
    }

    if (statusOptions.isEmpty) return;

    String selectedStatus = statusOptions.first;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text(
            'Update Status Pesanan',
            style: TextStyle(
              color: cocoaRose,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih status pesanan:',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: silverveil),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedStatus,
                    isExpanded: true,
                    items: statusOptions.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          selectedStatus = value;
                        });
                      }
                    },
                  ),
                ),
              ),
              if (selectedStatus == 'Dikirim' && isGoSend) ...[
                const SizedBox(height: 12),
                const Text(
                  'Pastikan data kurir sudah disimpan melalui tombol Data Kurir.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Batal',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                if (selectedStatus == 'Dikirim' && isGoSend) {
                  final hasCourier = order['courierName'] != null &&
                      order['courierName'].toString().isNotEmpty &&
                      order['courierPhone'] != null &&
                      order['courierPhone'].toString().isNotEmpty &&
                      order['courierPlate'] != null &&
                      order['courierPlate'].toString().isNotEmpty;

                  if (!hasCourier) {
                    Navigator.pop(dialogContext);
                    _showError("Isi Data Kurir terlebih dahulu!");
                    return;
                  }
                }

                Navigator.pop(dialogContext);

                await _updateStatus(
                  order['id'],
                  selectedStatus,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: cocoaRose,
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(int id, String status) async {
    try {
      await ApiServices.patch("/orders/$id/status", {
        "status": status,
      });

      await _fetchOrders();

      if (mounted) {
        _showSuccess("Status berhasil diubah menjadi $status");
      }
    } catch (e) {
      if (mounted) {
        _showError("Gagal mengubah status: $e");
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: cocoaRose,
        title: const Text(
          'Pesanan Masuk',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: cocoaRose),
            )
          : RefreshIndicator(
              color: cocoaRose,
              onRefresh: _fetchOrders,
              child: orders.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 200),
                        Center(
                          child: Text(
                            "Belum ada pesanan aktif.",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(15),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        return _buildOrderCard(orders[index]);
                      },
                    ),
            ),
    );
  }

  Widget _buildOrderCard(dynamic order) {
    final status = order['status']?.toString() ?? 'Menunggu';
    final isSelesai = status == 'Selesai';
    final isBatal = status == 'Dibatalkan';
    final isPickup = order['shippingMethod'] == 'Ambil di Toko';
    final isGoSend = order['shippingMethod'] == 'GoSend';

    Color statusColor = Colors.orange;
    if (status == 'Diproses') statusColor = Colors.blue;
    if (status == 'Dikirim') statusColor = Colors.blueAccent;
    if (isSelesai) statusColor = Colors.green;
    if (isBatal) statusColor = Colors.red;

    final productName = order['productName'] ?? 'Nama Produk';
    final productImage = order['productImage'] ?? '';
    final productDesc = order['productDescription'] ?? '-';
    final buyerName = order['recipientName'] ?? 'Pembeli';
    final buyerPhone = order['phone'] ?? '-';
    final buyerAddress = order['shippingAddress'] ?? '-';

    final hasCourier = order['courierName'] != null &&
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
              ClipRRect(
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
                    Text(
                      productDesc,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: silverveil,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Penerima: $buyerName",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "No HP: $buyerPhone",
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
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: winterMist.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Metode Pengiriman: ${order['shippingMethod']}",
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: cocoaRose,
                  ),
                ),
                const SizedBox(height: 5),
                if (!isPickup)
                  Text(
                    "Alamat : $buyerAddress",
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                    ),
                  ),
                const SizedBox(height: 5),
                Text(
                  "Pembayaran: ${order['paymentMethod']} "
                  "(${order['paymentStatus']})",
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.blueGrey,
                  ),
                ),
                if (hasCourier) ...[
                  const Divider(height: 15),
                  Text(
                    "Kurir: ${order['courierName']}",
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  Text(
                    "Plat Nomor: ${order['courierPlate'] ?? '-'}",
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.green,
                    ),
                  ),
                  Text(
                    "HP Kurir: ${order['courierPhone'] ?? '-'}",
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.green,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total Pendapatan",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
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
          if (!isSelesai && !isBatal) ...[
            const SizedBox(height: 15),
            if (isGoSend) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showCourierDialog(order),
                  icon: const Icon(Icons.delivery_dining, size: 18),
                  label: Text(
                    hasCourier ? 'Edit Data Kurir' : 'Data Kurir',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cocoaRose,
                    side: const BorderSide(color: cocoaRose),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showUpdateStatusDialog(order),
                style: ElevatedButton.styleFrom(
                  backgroundColor: cocoaRose,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                child: const Text(
                  'Update Status Pesanan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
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