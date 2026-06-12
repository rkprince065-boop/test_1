import 'package:flutter/material.dart';
import 'bkash_payment_screen.dart';

class CheckoutPage extends StatelessWidget {
  final String tutorName;
  final double amount;

  const CheckoutPage({
    super.key, 
    required this.tutorName, 
    required this.amount,
  });

  // Simulating an API call to your backend server to generate a bKash URL
  Future<Map<String, String>?> initiateBkashPayment() async {
    // In production, your app will ask your backend to talk to the bKash API.
    // The backend will return a unique, one-time checkout URL.
    await Future.delayed(const Duration(seconds: 1)); // Simulating network lag
    
    return {
      // For Day 21 testing, we use a mock URL structure
      'checkout_url': 'https://sandbox.payment.bkash.com/redirect/tokenized/', 
      'success_url': 'https://yourbackend.com/api/bkash/success',
      'failure_url': 'https://yourbackend.com/api/bkash/fail',
    };
  }

  void openBkashGateway(BuildContext context) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Connecting to bKash... ⏳'), duration: Duration(seconds: 2)),
    );

    final paymentData = await initiateBkashPayment();

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    if (paymentData != null) {
      final result = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (context) => BkashPaymentScreen(
            bkashCheckoutUrl: paymentData['checkout_url']!,
            successCallbackUrl: paymentData['success_url']!,
            failureCallbackUrl: paymentData['failure_url']!,
          ),
        ),
      );

      if (!context.mounted) return;

      // Handle the result intercepted by the WebView
      if (result == 'SUCCESS') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('bKash Payment Successful! 🎉'), backgroundColor: Colors.green),
        );
        // Here you would update your Firestore Booking status to "Paid"
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment Failed or Cancelled.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Booking')),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(16.0),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Order Summary', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tutor:'),
                    Text(tutorName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Amount:'),
                    Text('৳ ${amount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () => openBkashGateway(context),
                  child: const Text('Pay with bKash', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}