import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentWebView extends StatefulWidget {
  final String paymentUrl;

  const PaymentWebView({super.key, required this.paymentUrl});

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late final WebViewController controller;
  bool _isDialogShown = false; // Biar pop-up nggak muncul 2x

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            // Debug: Lihat URL aslinya di terminal VS Code
            debugPrint("URL WEBVIEW: $url");

            // Cek kalau URL mengandung status sukses atau halaman finish
            if (!_isDialogShown &&
                (url.contains('status_code=200') ||
                    url.contains('transaction_status=settlement') ||
                    url.contains('finish'))) {
              _isDialogShown = true;
              _showSuccessDialog();
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          'Pembayaran Berhasil',
          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Terima kasih! Pesanan kamu akan segera diproses oleh penjual.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, 'success_order');
            },
            child: const Text(
              'OK, Lihat Pesanan',
              style: TextStyle(
                color: Color(0xFF684F48),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Pembayaran',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF684F48),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: WebViewWidget(controller: controller),
    );
  }
}
