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
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() => _isLoading = true);
          },
          onPageFinished: (String url) {
            setState(() => _isLoading = false);
            debugPrint("URL WEBVIEW: $url");
          },
          onNavigationRequest: (NavigationRequest request) {
            // Jika URL mengandung example.com atau status settlement (URL redirect Midtrans)
            if (request.url.contains('example.com') || 
                request.url.contains('status_code=200') || 
                request.url.contains('transaction_status=settlement')) {
              
              // Jika pop-up belum muncul, tampilkan pop-up
              if (!_isDialogShown) {
                _isDialogShown = true;
                _showSuccessDialog();
              }

              // Cegah WebView membuka URL example.com (biar gak layar putih)
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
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
            onPressed: () async {
              // 1. Tampilkan loading sebentar di dialog
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator()),
              );

              // 2. BERI JEDA 3 DETIK agar Webhook Vercel selesai update Database
              await Future.delayed(const Duration(seconds: 3));

              // 3. Tutup loading, tutup dialog, dan kembali ke halaman sebelumnya
              if (mounted) {
                Navigator.pop(context); // Tutup loading
                Navigator.pop(context); // Tutup AlertDialog
                Navigator.pop(context, 'success_order'); // Kembali ke halaman pesanan
              }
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
      body: Stack(
        children: [
          WebViewWidget(controller: controller),
          if (_isLoading) 
            const LinearProgressIndicator(
              color: Color(0xFF684F48),
            ),
        ],
      ),
    );
  }
}