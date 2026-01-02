import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:docpro/services/auth_service.dart';

// Data model for a subscription plan
class SubscriptionPlan {
  final String id;
  final String name;
  final double price;
  final int months;

  SubscriptionPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.months,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['id'],
      name: json['name'],
      price: double.parse(json['price'].toString()),
      months: int.parse(json['months'].toString()),
    );
  }
}

class RenewSubscriptionPage extends StatefulWidget {
  const RenewSubscriptionPage({super.key});

  @override
  State<RenewSubscriptionPage> createState() => _RenewSubscriptionPageState();
}

class _RenewSubscriptionPageState extends State<RenewSubscriptionPage> {
  bool _isProcessingPayment = false;
  bool _isLoadingConfig = true;
  List<SubscriptionPlan> _subscriptionPlans = [];
  SubscriptionPlan? _selectedPlan;
  String? _configError;

  late Razorpay _razorpay;
  final String _razorpayTestKey = "rzp_live_RBV1kpESQRFIyE";

  @override
  void initState() {
    super.initState();
    _fetchConfig();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> _fetchConfig() async {
    setState(() { _isLoadingConfig = true; _configError = null; });
    try {
      final uri = Uri.parse("https://receptionist.askmydok.com/app_backend/get_config.php");
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final config = jsonDecode(response.body);
        final plansData = config['subscription_plans'] as List?;
        if (plansData != null && plansData.isNotEmpty) {
          setState(() {
            _subscriptionPlans = plansData.map((data) => SubscriptionPlan.fromJson(data)).toList();
            _selectedPlan = _subscriptionPlans.first;
            _isLoadingConfig = false;
          });
        } else {
          throw Exception("No subscription plans found.");
        }
      } else {
        throw Exception("Failed to load plans.");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingConfig = false;
        _configError = "Could not fetch subscription plans. Please try again.";
      });
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    if (mounted) setState(() => _isProcessingPayment = true);
    _showStatus('Payment Successful! Updating your subscription...', isError: false);
    _submitRenewal(response.paymentId!);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (mounted) setState(() => _isProcessingPayment = false);
    _showStatus('Payment Failed: ${response.message}', isError: true);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _showStatus('Processing via External Wallet...', isError: false);
  }

  void _startPayment() async {
    if (_selectedPlan == null) {
      _showStatus("Please select a plan.", isError: true);
      return;
    }
    setState(() => _isProcessingPayment = true);
    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showStatus("Session expired. Please log in again.", isError: true);
      setState(() => _isProcessingPayment = false);
      return;
    }
    final amountInPaisa = (_selectedPlan!.price * 100).toInt();
    var options = {
      'key': _razorpayTestKey,
      'amount': amountInPaisa,
      'name': 'DocPro Subscription Renewal',
      'description': 'Renew for: ${_selectedPlan!.name}',
      'prefill': {'email': user.email},
      'theme': {'color': '#193C8D'}
    };
    try {
      _razorpay.open(options);
    } catch (e) {
      _showStatus('Error starting payment: $e', isError: true);
      if (mounted) setState(() => _isProcessingPayment = false);
    }
  }

  Future<void> _submitRenewal(String paymentId) async {
    final user = AuthService.instance.currentUser;
    if (user == null || _selectedPlan == null) {
      _showStatus("Cannot submit renewal. User or plan not selected.", isError: true);
      return;
    }
    try {
      final url = Uri.parse("https://skyblue-rail-928107.hostingersite.com/app_backend/renew_subscription.php");
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': user.id,
          'paymentId': paymentId,
          'subscriptionMonths': _selectedPlan!.months,
        }),
      );
      final responseData = jsonDecode(response.body);
      if (response.statusCode == 200 && responseData['status'] == 'success') {
        _showStatus("Subscription renewed successfully!", isError: false);
        Navigator.of(context).pop(true); // Pop page and return true for success
      } else {
        throw Exception(responseData['message'] ?? 'Failed to update subscription.');
      }
    } catch (e) {
      _showStatus('An error occurred: $e', isError: true);
      if (mounted) setState(() => _isProcessingPayment = false);
    }
  }

  void _showStatus(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade600,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Renew Subscription', style: GoogleFonts.lato()),
        backgroundColor: const Color(0xFF193C8D),
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[100],
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoadingConfig) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_configError != null) {
      return Center(child: Text(_configError!, style: const TextStyle(color: Colors.red)));
    }
    if (_isProcessingPayment) {
      return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(), SizedBox(height: 16), Text("Processing...")]));
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Icon(Icons.workspace_premium_outlined, size: 70, color: Colors.green.shade700),
          const SizedBox(height: 16),
          Text('Choose Your New Plan', textAlign: TextAlign.center, style: GoogleFonts.lato(fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Select a new subscription to continue accessing all features.', textAlign: TextAlign.center, style: GoogleFonts.lato(fontSize: 16, color: Colors.grey.shade700)),
          const SizedBox(height: 30),
          Card(
            elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  DropdownButtonFormField<SubscriptionPlan>(
                    value: _selectedPlan,
                    items: _subscriptionPlans.map((plan) {
                      return DropdownMenuItem<SubscriptionPlan>(value: plan, child: Text('${plan.name} - ₹${plan.price.toStringAsFixed(2)}'));
                    }).toList(),
                    onChanged: (SubscriptionPlan? newValue) => setState(() => _selectedPlan = newValue),
                    decoration: const InputDecoration(labelText: 'Select Plan', border: OutlineInputBorder(), prefixIcon: Icon(Icons.card_membership)),
                  ),
                  const Divider(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Total Amount", style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(_selectedPlan == null ? '₹--.--' : '₹${_selectedPlan!.price.toStringAsFixed(2)}', style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity, height: 50,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.payment, color: Colors.white),
              label: Text('Pay & Renew', style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold)),
              onPressed: _selectedPlan == null ? null : _startPayment,
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.green.shade600,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}