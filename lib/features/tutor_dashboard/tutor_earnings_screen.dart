import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TutorEarningsScreen extends StatefulWidget {
  const TutorEarningsScreen({super.key});

  @override
  State<TutorEarningsScreen> createState() => _TutorEarningsScreenState();
}

class _TutorEarningsScreenState extends State<TutorEarningsScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _accountNumberController = TextEditingController();
  String _selectedMethod = 'bKash';
  bool _isProcessing = false;

  // 1. The Withdrawal Logic
  Future<void> _requestWithdrawal(double currentBalance) async {
    final double? requestedAmount = double.tryParse(_amountController.text.trim());
    final String accountNum = _accountNumberController.text.trim();

    if (requestedAmount == null || requestedAmount < 500) {
      _showError('Minimum withdrawal amount is ৳500');
      return;
    }
    if (requestedAmount > currentBalance) {
      _showError('Insufficient funds');
      return;
    }
    if (accountNum.length != 11) {
      _showError('Enter a valid 11-digit account number');
      return;
    }

    setState(() => _isProcessing = true);

    try {
      // Use a Firestore Batch to ensure both operations succeed or fail together
      final batch = FirebaseFirestore.instance.batch();
      
      // A. Create the Withdrawal Request
      final requestRef = FirebaseFirestore.instance.collection('withdrawals').doc();
      batch.set(requestRef, {
        'tutorId': currentUser!.uid,
        'amount': requestedAmount,
        'method': _selectedMethod,
        'accountNumber': accountNum,
        'status': 'pending', // You (Admin) will change this to 'completed' later
        'timestamp': FieldValue.serverTimestamp(),
      });

      // B. Deduct the requested amount from their available balance
      final userRef = FirebaseFirestore.instance.collection('users').doc(currentUser!.uid);
      batch.update(userRef, {
        'availableBalance': FieldValue.increment(-requestedAmount),
      });

      await batch.commit();

      if (!mounted) return;
      Navigator.pop(context); // Close the bottom sheet
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Withdrawal request submitted! 💸'), backgroundColor: Colors.green),
      );
      
      _amountController.clear();
      _accountNumberController.clear();

    } catch (e) {
      _showError('Error processing request: $e');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  // 2. The Bottom Sheet UI for Requesting Cash
  void _showWithdrawalSheet(double currentBalance) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24, right: 24, top: 24,
        ),
        child: StatefulBuilder(
          builder: (context, setSheetState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Request Withdrawal', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              // Dropdown for Method
              DropdownButtonFormField<String>(
                value: _selectedMethod,
                decoration: const InputDecoration(labelText: 'Transfer Method', border: OutlineInputBorder()),
                items: ['bKash', 'Nagad', 'Bank Transfer'].map((String method) {
                  return DropdownMenuItem(value: method, child: Text(method));
                }).toList(),
                onChanged: (val) => setSheetState(() => _selectedMethod = val!),
              ),
              const SizedBox(height: 16),
              
              // Account Number Input
              TextField(
                controller: _accountNumberController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Account Number',
                  prefixIcon: const Icon(Icons.phone_android),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 16),

              // Amount Input
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Amount (৳)',
                  helperText: 'Available: ৳${currentBalance.toStringAsFixed(0)}',
                  prefixIcon: const Icon(Icons.attach_money),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 24),

              _isProcessing
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.blue.shade600,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        // Call the main class method, but tell the sheet to rebuild if loading
                        setSheetState(() => _isProcessing = true);
                        _requestWithdrawal(currentBalance).then((_) {
                          if (mounted) setSheetState(() => _isProcessing = false);
                        });
                      },
                      child: const Text('Confirm Request', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) return const Center(child: Text('Not logged in'));

    return Scaffold(
      appBar: AppBar(title: const Text('Earnings & Wallet')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(currentUser!.uid).snapshots(),
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final userData = userSnapshot.data?.data() as Map<String, dynamic>? ?? {};
          // Default to 0 if the field doesn't exist yet
          final availableBalance = (userData['availableBalance'] ?? 0).toDouble();

          return Column(
            children: [
              // 3. The Top Wallet Card
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.blue.shade800, Colors.blue.shade500]),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
                ),
                child: Column(
                  children: [
                    const Text('Available Balance', style: TextStyle(color: Colors.white70, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('৳${availableBalance.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.account_balance_wallet, color: Colors.blue),
                      label: const Text('Withdraw Funds', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(45),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => _showWithdrawalSheet(availableBalance),
                    ),
                  ],
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Withdrawal History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),

              // 4. The Transaction History List
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('withdrawals')
                      .where('tutorId', isEqualTo: currentUser!.uid)
                      .orderBy('timestamp', descending: true)
                      .snapshots(),
                  builder: (context, withdrawalSnapshot) {
                    if (!withdrawalSnapshot.hasData) return const Center(child: CircularProgressIndicator());
                    
                    final requests = withdrawalSnapshot.data!.docs;
                    if (requests.isEmpty) {
                      return const Center(child: Text('No withdrawal history yet.', style: TextStyle(color: Colors.grey)));
                    }

                    return ListView.builder(
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final req = requests[index].data() as Map<String, dynamic>;
                        final isPending = req['status'] == 'pending';
                        
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isPending ? Colors.orange.shade100 : Colors.green.shade100,
                            child: Icon(
                              isPending ? Icons.pending_actions : Icons.check_circle,
                              color: isPending ? Colors.orange : Colors.green,
                            ),
                          ),
                          title: Text('Withdrawal via ${req['method']}'),
                          subtitle: Text('Account: ****${req['accountNumber'].toString().substring(7)}'),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('-৳${req['amount']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text(req['status'].toString().toUpperCase(), 
                                style: TextStyle(fontSize: 10, color: isPending ? Colors.orange : Colors.green, fontWeight: FontWeight.bold)
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}