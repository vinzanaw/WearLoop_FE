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
  bool _isDialogShown = false;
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
            final url = request.url;

            if (url.contains('example.com')) {
              final isSuccess = url.contains('transaction_status=settlement') ||
                  url.contains('transaction_status=capture');

              final isCancel = url.contains('transaction_status=deny') ||
                  url.contains('transaction_status=cancel') ||
                  url.contains('transaction_status=expire');

              if (isSuccess) {
                if (!_isDialogShown) {
                  _isDialogShown = true;
                  _showSuccessDialog();
                }
              } else if (isCancel) {
                if (!_isDialogShown) {
                  _isDialogShown = true;
                  _showCancelDialog();
                }
              }

              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  Future<void> _confirmCancel() async {
    if (_isDialogShown) return;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          'Batalkan Pembayaran?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Kamu bisa memilih metode pembayaran lain setelah ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Lanjut Bayar',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Ganti Metode',
              style: TextStyle(
                color: Color(0xFF684F48),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      Navigator.pop(context, 'cancel_payment');
    }
  }

  void _showCancelDialog() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          'Pembayaran Dibatalkan',
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Kamu bisa memilih metode pembayaran lain.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, 'cancel_payment');
            },
            child: const Text(
              'Ganti Metode',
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
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(
                  child: CircularProgressIndicator(),
                ),
              );

              await Future.delayed(const Duration(seconds: 3));

              if (mounted) {
                Navigator.pop(context);
                Navigator.pop(context);
                Navigator.pop(context, 'success_order');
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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _confirmCancel();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _confirmCancel,
          ),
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
      ),
    );
  }
}