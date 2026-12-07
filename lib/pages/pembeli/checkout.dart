import 'package:fe/pages/pembeli/payment.dart';
import 'package:flutter/material.dart';
import '../../service/api.dart';

class CheckoutPage extends StatefulWidget {
  final dynamic product;

  const CheckoutPage({super.key, required this.product});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final recipientController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  String shippingMethod = 'GoSend';
  String paymentMethod = 'Digital';
  bool isLoading = false;

  static const Color cocoaRose = Color(0xFF684F48);
  static const Color winterMist = Color(0xFFD6E9ED);
  static const Color silverveil = Color(0xFF93A8AD);

  @override
  void dispose() {
    recipientController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  String formatRupiah(dynamic price) {
    final number = double.tryParse(price.toString()) ?? 0.0;
    final String numberString = number == number.roundToDouble() 
        ? number.toInt().toString() 
        : number.toString();
    return 'Rp ${numberString.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]}.')}';
  }

  Future<void> _prosesCheckout() async {
    FocusScope.of(context).unfocus();

    if (recipientController.text.trim().isEmpty || 
        phoneController.text.trim().isEmpty || 
        addressController.text.trim().isEmpty) {
      _showError("Semua data alamat wajib diisi!");
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await ApiServices.post("/orders", {
        "productId": int.parse(widget.product['id'].toString()),
        "recipientName": recipientController.text.trim(),
        "phone": phoneController.text.trim(),
        "shippingAddress": addressController.text.trim(),
        "shippingMethod": shippingMethod,
        "paymentMethod": paymentMethod,
      });

      if (mounted) {
        final String? paymentUrl = response['data']?['paymentUrl'];

        if (paymentMethod == 'Digital' && paymentUrl != null) {
          // PENTING: Pakai await push, bukan pushReplacement
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PaymentWebView(paymentUrl: paymentUrl),
            ),
          );

          if (result == 'success_order') {
            // Jika Midtrans sukses, teruskan sinyal ke halaman Detail/Home
            if (mounted) Navigator.pop(context, 'success_order');
          } else {
            // Jika user nge-back (batal bayar), tetap di halaman Checkout
            if (mounted) _showError("Pembayaran belum diselesaikan. Kamu bisa cek tab Order untuk membayar.");
          }
        } else {
          _showCodDialog();
        }
      }
    } catch (e) {
      _showError("Checkout Gagal: ${e.toString().replaceAll("Exception: ", "")}");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showCodDialog() {
    String pesan = shippingMethod == 'Ambil di Toko'
        ? 'Pesanan berhasil. Silakan datang ke toko dan bayar tunai ke penjual.'
        : 'Pesanan berhasil. Kurir akan mengambil barang ke toko, lalu mengantarnya ke rumahmu. Siapkan uang tunai untuk dibayarkan ke kurir.';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Pesanan COD Dibuat', style: TextStyle(color: cocoaRose, fontWeight: FontWeight.bold)),
        content: Text(pesan),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); 
              Navigator.pop(context, 'success_order'); 
            },
            child: const Text('Mengerti', style: TextStyle(color: cocoaRose, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    double basePrice = double.tryParse(widget.product['price'].toString()) ?? 0.0;
    bool isPickup = shippingMethod == 'Ambil di Toko';
    
    double total = isPickup ? basePrice - 25000 : basePrice;
    if (total < 0) total = 0;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: cocoaRose,
        title: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductInfo(),
            const SizedBox(height: 20),
            _buildAlamatSection(),
            const SizedBox(height: 20),
            _buildShippingSection(),
            const SizedBox(height: 20),
            _buildPaymentSection(),
            const SizedBox(height: 30),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(basePrice, total, isPickup),
    );
  }

  Widget _buildProductInfo() {
    final desc = widget.product['description']?.toString() ?? '-';
    final stock = widget.product['stock']?.toString() ?? '1';
    final seller = widget.product['seller']?.toString() ?? 'Penjual';

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  widget.product['imageUrl'] ?? '',
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(width: 70, height: 70, color: winterMist, child: const Icon(Icons.image)),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.product['name'] ?? 'Nama Produk', 
                      maxLines: 2, 
                      overflow: TextOverflow.ellipsis, 
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      formatRupiah(widget.product['price']), 
                      style: TextStyle(fontWeight: FontWeight.bold, color: cocoaRose, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 25),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                width: 80,
                child: Text('Deskripsi', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ),
              Expanded(
                child: Text(desc, style: const TextStyle(fontSize: 12, color: Colors.black87)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(
                width: 80,
                child: Text('Stok', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ),
              Text('$stock item', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(
                width: 80,
                child: Text('Penjual', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ),
              Text(seller, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAlamatSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Alamat Pengiriman', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              TextField(
                controller: recipientController,
                decoration: const InputDecoration(
                  icon: Icon(Icons.person_outline, color: silverveil),
                  hintText: 'Nama Penerima',
                  hintStyle: TextStyle(fontSize: 13, color: silverveil),
                  border: InputBorder.none,
                ),
              ),
              const Divider(height: 1),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  icon: Icon(Icons.phone_outlined, color: silverveil),
                  hintText: 'Nomor Telepon',
                  hintStyle: TextStyle(fontSize: 13, color: silverveil),
                  border: InputBorder.none,
                ),
              ),
              const Divider(height: 1),
              TextField(
                controller: addressController,
                maxLines: 3,
                decoration: const InputDecoration(
                  icon: Icon(Icons.location_on_outlined, color: silverveil),
                  hintText: 'Alamat Lengkap',
                  hintStyle: TextStyle(fontSize: 13, color: silverveil),
                  border: InputBorder.none,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShippingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Metode Pengiriman', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              RadioListTile<String>(
                title: const Text('Diantar (GoSend)', style: TextStyle(fontSize: 13)),
                value: 'GoSend',
                groupValue: shippingMethod,
                activeColor: cocoaRose,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                onChanged: (val) => setState(() => shippingMethod = val!),
              ),
              const Divider(height: 1),
              RadioListTile<String>(
                title: const Text('Ambil di Toko', style: TextStyle(fontSize: 13)),
                value: 'Ambil di Toko',
                groupValue: shippingMethod,
                activeColor: cocoaRose,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                onChanged: (val) => setState(() => shippingMethod = val!),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Metode Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              RadioListTile<String>(
                title: const Text('Pembayaran Digital (Midtrans)', style: TextStyle(fontSize: 13)),
                value: 'Digital',
                groupValue: paymentMethod,
                activeColor: cocoaRose,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                onChanged: (val) => setState(() => paymentMethod = val!),
              ),
              const Divider(height: 1),
              RadioListTile<String>(
                title: const Text('COD (Bayar Tunai)', style: TextStyle(fontSize: 13)),
                value: 'COD',
                groupValue: paymentMethod,
                activeColor: cocoaRose,
                contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                onChanged: (val) => setState(() => paymentMethod = val!),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(double basePrice, double total, bool isPickup) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white, 
        border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.2))),
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Harga', style: TextStyle(fontSize: 12, color: Colors.grey)),
              if (isPickup) ...[
                Text(
                  formatRupiah(basePrice),
                  style: const TextStyle(fontSize: 12, color: Colors.grey, decoration: TextDecoration.lineThrough),
                ),
              ],
              Text(
                formatRupiah(total),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: cocoaRose),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : _prosesCheckout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: cocoaRose,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Bayar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}