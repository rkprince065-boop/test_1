import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class BkashPaymentScreen extends StatefulWidget {
  final String bkashCheckoutUrl;
  final String successCallbackUrl;
  final String failureCallbackUrl;

  const BkashPaymentScreen({
    super.key,
    required this.bkashCheckoutUrl,
    required this.successCallbackUrl,
    required this.failureCallbackUrl,
  });

  @override
  State<BkashPaymentScreen> createState() => _BkashPaymentScreenState();
}

class _BkashPaymentScreenState extends State<BkashPaymentScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            // Intercept Success Redirect
            if (url.startsWith(widget.successCallbackUrl)) {
              Navigator.pop(context, 'SUCCESS');
            } 
            // Intercept Failure/Cancel Redirect
            else if (url.startsWith(widget.failureCallbackUrl)) {
              Navigator.pop(context, 'FAILED');
            }
          },
          onPageFinished: (String url) {
            if (mounted) {
              setState(() => _isLoading = false);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.bkashCheckoutUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('bKash Secure Checkout'),
        backgroundColor: Colors.pink, // bKash brand color
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: Colors.pink),
            ),
        ],
      ),
    );
  }
}