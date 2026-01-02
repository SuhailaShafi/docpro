import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:docpro/services/auth_service.dart'; // Ensure this path is correct

class EarningsPage extends StatefulWidget {
  const EarningsPage({super.key});

  @override
  State<EarningsPage> createState() => _EarningsPageState();
}

class _EarningsPageState extends State<EarningsPage> {
  bool _isLoading = true;
  String? _error;
  double _totalEarnings = 0.0;
  List<dynamic> _recentTransactions = [];
  static const kBackgroundColor = Color(0xFFF4F7FF);
  static const kPrimaryColor = Color(0xFF0033A0);

  @override
  void initState() {
    super.initState();
    _fetchEarningsData();
  }

  Future<void> _fetchEarningsData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = AuthService.instance.currentUser;
      if (user == null) throw Exception("Not logged in");

      final url = Uri.parse("https://receptionist.askmydok.com/app_backend/get_doctor_earnings.php?doctor_id=${user.id}");
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        setState(() {
          _totalEarnings = double.tryParse(data['total_earnings'].toString()) ?? 0.0;
          _recentTransactions = data['recent_transactions'];
        });
      } else {
        throw Exception(data['message'] ?? 'Failed to load earnings.');
      }
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst("Exception: ", "");
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  bool _isClaimWindowOpen() {
    final now = DateTime.now();
    // Payout window: March 31 to April 10 inclusive.
    final isMarchWindow = now.month == 3 && now.day == 31;
    final isAprilWindow = now.month == 4 && now.day >= 1 && now.day <= 10;
    return isMarchWindow || isAprilWindow;
  }

  void _showClaimDialog() {
    final formKey = GlobalKey<FormState>();
    final accHolderNameController = TextEditingController();
    final accNumberController = TextEditingController();
    final bankNameController = TextEditingController();
    final branchNameController = TextEditingController();
    final ifscCodeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Claim Your Earnings"),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Enter your bank details to claim ₹${_totalEarnings.toStringAsFixed(2)}. The amount will be transferred within 5-7 working days."),
                  const SizedBox(height: 16),
                  TextFormField(controller: accHolderNameController, decoration: const InputDecoration(labelText: "Account Holder Name"), validator: (v) => v!.isEmpty ? "Required" : null),
                  TextFormField(controller: accNumberController, decoration: const InputDecoration(labelText: "Account Number"), validator: (v) => v!.isEmpty ? "Required" : null),
                  TextFormField(controller: bankNameController, decoration: const InputDecoration(labelText: "Bank Name"), validator: (v) => v!.isEmpty ? "Required" : null),
                  TextFormField(controller: branchNameController, decoration: const InputDecoration(labelText: "Branch Name (Optional)")),
                  TextFormField(controller: ifscCodeController, decoration: const InputDecoration(labelText: "IFSC Code"), validator: (v) => v!.isEmpty ? "Required" : null),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(context).pop(); // Close dialog first
                  _submitClaim({
                    'account_holder_name': accHolderNameController.text,
                    'account_number': accNumberController.text,
                    'bank_name': bankNameController.text,
                    'branch_name': branchNameController.text,
                    'ifsc_code': ifscCodeController.text,
                  });
                }
              },
              child: const Text("Submit Claim"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submitClaim(Map<String, dynamic> bankDetails) async {
    setState(() => _isLoading = true);
    try {
      final user = AuthService.instance.currentUser;
      if (user == null) throw Exception("Not logged in");

      final url = Uri.parse("https://receptionist.askmydok.com/app_backend/submit_payout_request.php");
      final body = {
        'doctor_id': user.id,
        ...bankDetails,
      };

      final response = await http.post(url, headers: {'Content-Type': 'application/json'}, body: jsonEncode(body));
      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message']), backgroundColor: Colors.green));
        _fetchEarningsData(); // Refresh the data to show 0 earnings
      } else {
        throw Exception(data['message'] ?? 'Claim submission failed.');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst("Exception: ", "")), backgroundColor: Colors.red));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text("My Earnings" , style:  TextStyle(color: Colors.white),),
        backgroundColor: kPrimaryColor,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchEarningsData,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Center(child: Text("Error: $_error"))
            : ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Earnings Summary Card
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text("Total Unclaimed Earnings", style: TextStyle(fontSize: 18, color: Colors.grey)),
                    const SizedBox(height: 8),
                    Text("₹${_totalEarnings.toStringAsFixed(2)}", style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _totalEarnings > 0 && _isClaimWindowOpen() ? _showClaimDialog : null,
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15)),
                      child: const Text("Claim Earnings"),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Payout window is from 31st March to 10th April.",
                      style: TextStyle(fontSize: 12, color: _isClaimWindowOpen() ? Colors.green : Colors.orange),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Recent Transactions List
            const Text("Recent Transactions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _recentTransactions.isEmpty
                ? const Text("No recent transactions found.")
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _recentTransactions.length,
              itemBuilder: (context, index) {
                final transaction = _recentTransactions[index];
                final earnedAt = DateTime.parse(transaction['earned_at']);
                final formattedDate = DateFormat.yMMMd().add_jm().format(earnedAt);
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.person, color: Colors.blue),
                    title: Text(transaction['patient_name']),
                    subtitle: Text(formattedDate),
                    trailing: Text(
                      "+ ₹${double.tryParse(transaction['amount'].toString())?.toStringAsFixed(2) ?? '0.00'}",
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}