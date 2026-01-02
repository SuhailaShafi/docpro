import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:docpro/pending_verification_page.dart';
import 'package:docpro/services/auth_service.dart';

// Your SubscriptionPlan model (no changes needed)
class SubscriptionPlan {
  final String id; final String name; final double price; final int months;
  SubscriptionPlan({ required this.id, required this.name, required this.price, required this.months, });
  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['id'], name: json['name'],
      price: double.parse(json['price'].toString()),
      months: int.parse(json['months'].toString()),
    );
  }
}

class PaymentPage extends StatefulWidget {
  final Map<String, dynamic> profileData;
  const PaymentPage({super.key, required this.profileData});
  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  // State variables (no changes)
  bool _isProcessingPayment = false; bool _isLoadingConfig = true; List<SubscriptionPlan> _subscriptionPlans = [];
  SubscriptionPlan? _selectedPlan; String? _configError; late Razorpay _razorpay;
  final String _razorpayTestKey = "rzp_live_RBV1kpESQRFIyE"; Timer? _paymentTimer; bool _showCancelOption = false;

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
  void dispose() { _razorpay.clear(); _paymentTimer?.cancel(); super.dispose(); }

  // _fetchConfig and payment handlers (no changes)
  Future<void> _fetchConfig() async { setState(() { _isLoadingConfig = true; _configError = null; }); try { final uri = Uri.parse("https://receptionist.askmydok.com/app_backend/get_config.php"); final response = await http.get(uri).timeout(const Duration(seconds: 10)); if (response.statusCode == 200) { final config = jsonDecode(response.body); final plansData = config['subscription_plans'] as List?; if (plansData != null && plansData.isNotEmpty) { setState(() { _subscriptionPlans = plansData.map((data) => SubscriptionPlan.fromJson(data)).toList(); _selectedPlan = _subscriptionPlans.first; _isLoadingConfig = false; }); } else { throw Exception("No subscription plans found in server response."); } } else { throw Exception("Failed to load configuration. Status: ${response.statusCode}"); } } catch (e) { if (kDebugMode) { print("--- FETCH CONFIG FAILED ---\n$e"); } if (!mounted) return; setState(() { _isLoadingConfig = false; _configError = "Could not fetch subscription plans. Please try again."; }); } }
  void _handlePaymentSuccess(PaymentSuccessResponse response) { _paymentTimer?.cancel(); if (mounted) setState(() { _isProcessingPayment = true; _showCancelOption = false; }); _showStatus('Payment Successful! Submitting your profile...', isError: false); _submitProfileForVerification(response.paymentId!); }
  void _handlePaymentError(PaymentFailureResponse response) { _paymentTimer?.cancel(); if (mounted) setState(() { _isProcessingPayment = false; _showCancelOption = false; }); _showStatus('Payment Failed: ${response.message}', isError: true); }
  void _handleExternalWallet(ExternalWalletResponse response) { _paymentTimer?.cancel(); _showStatus('Processing via External Wallet: ${response.walletName}', isError: false); }
  void _startPayment() async { if (_isProcessingPayment) return; final connectivityResult = await (Connectivity().checkConnectivity()); if (connectivityResult.contains(ConnectivityResult.none)) { _showStatus("No Internet Connection.", isError: true); return; } if (_selectedPlan == null) { _showStatus("Please select a subscription plan.", isError: true); return; } setState(() { _isProcessingPayment = true; _showCancelOption = false; }); _paymentTimer = Timer(const Duration(seconds: 8), () { if (mounted && _isProcessingPayment) setState(() => _showCancelOption = true); }); final String contact = widget.profileData['phone_number'] ?? ''; final String email = AuthService.instance.currentUser?.email ?? 'default@email.com'; final amountInPaisa = (_selectedPlan!.price * 100).toInt(); var options = { 'key': _razorpayTestKey, 'amount': amountInPaisa, 'name': 'DocPro Profile Verification', 'description': 'Subscription: ${_selectedPlan!.name}', 'prefill': {'contact': contact, 'email': email}, 'theme': {'color': '#193C8D'} }; try { _razorpay.open(options); } catch (e) { _paymentTimer?.cancel(); _showStatus('Error starting payment: $e', isError: true); if(mounted) setState(() => _isProcessingPayment = false); } }
  void _cancelPaymentAttempt() { _paymentTimer?.cancel(); if(mounted) { setState(() { _isProcessingPayment = false; _showCancelOption = false; }); _showStatus("Payment attempt cancelled.", isError: false); } }

  // --- MODIFIED: This function now has enhanced logging ---
  Future<void> _submitProfileForVerification(String paymentId) async {
    final Uri apiUri = Uri.parse("https://receptionist.askmydok.com/app_backend/create_doctor_profile.php");
    if (!_isProcessingPayment && mounted) setState(() => _isProcessingPayment = true);

    // This variable will hold the raw server response for debugging
    String rawResponseBody = "No response received.";

    try {
      if (kDebugMode) {
        debugPrint("[SUBMIT PROFILE] Starting submission...");
      }
      final user = AuthService.instance.currentUser;
      if (user == null) throw Exception('Your session has expired.');
      if (_selectedPlan == null) throw Exception('No subscription plan was selected.');

      final request = http.MultipartRequest('POST', apiUri);
      request.fields.addAll({
        'user_id': user.id.toString(),
        'payment_id': paymentId,
        'full_name': widget.profileData['full_name'] ?? '',
        'dob': widget.profileData['dob'] ?? '',
        'phone_number': widget.profileData['phone_number'] ?? '',
        'state': widget.profileData['state'] ?? '',
        'city': widget.profileData['city'] ?? '',
        'location': widget.profileData['location'] ?? '',
        'specialty': widget.profileData['specialty'] ?? '',
        'degree': widget.profileData['degree'] ?? '',
        'hospital_name': widget.profileData['hospital_name'] ?? '',
        'experience': widget.profileData['experience'] ?? '',
        'fees': widget.profileData['fees'] ?? '',
        'about': widget.profileData['about'] ?? '',
        'education': widget.profileData['education'] ?? '[]',
        'specializations': widget.profileData['specializations'] ?? '[]',
        'achievements': widget.profileData['achievements'] ?? '',
        'service': widget.profileData['service'] ?? '[]',
        'procedure': widget.profileData['procedure'] ?? '[]',
        'registration': widget.profileData['registration'] ?? '[]',
        'availability': widget.profileData['availability'] ?? '{}',
        'subscription_months': _selectedPlan!.months.toString(),
      });
      if (kDebugMode) {
        debugPrint("[SUBMIT PROFILE] Fields prepared. Adding files...");
      }
      File? profileImage = widget.profileData['profile_image_file'];
      if (profileImage != null && await profileImage.exists()) { request.files.add(await http.MultipartFile.fromPath('profile_image_file', profileImage.path)); }
      List<File> documents = widget.profileData['document_files'] ?? [];
      for (var docFile in documents) { if (await docFile.exists()) request.files.add(await http.MultipartFile.fromPath('document_files[]', docFile.path)); }

      if (kDebugMode) {
        debugPrint("[SUBMIT PROFILE] Sending request to server...");
      }
      final streamedResponse = await request.send().timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamedResponse);

      // Capture the raw response for logging
      rawResponseBody = response.body;
      if (kDebugMode) {
        debugPrint("[SUBMIT PROFILE] Received response. Status: ${response
            .statusCode}");
      }
      if (kDebugMode) {
        debugPrint("[SUBMIT PROFILE] RAW RESPONSE BODY:\n$rawResponseBody");
      }

      if (!mounted) return;

      // Now, try to decode. This is where the FormatException happens.
      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 && responseData['status'] == 'success') {
        if (kDebugMode) {
          debugPrint("[SUBMIT PROFILE] Success! Navigating to pending page.");
        }
        await AuthService.instance.markProfileAsComplete();
        Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const PendingVerificationPage()), (route) => false);
      } else {
        throw Exception(responseData['message'] ?? 'Profile submission failed.');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("[SUBMIT PROFILE] An error occurred in the try block.");
      }
      String errorMessage = "An unexpected error occurred: $e";

      // Check if it's a format exception and show the raw body
      if (e is FormatException) {
        errorMessage = "The server sent an invalid response. Check the Debug Console for the server's raw output.";
        if (kDebugMode) {
          debugPrint(
              "--- RAW SERVER RESPONSE THAT CAUSED FORMAT EXCEPTION ---\n$rawResponseBody\n---------------------------------------------------");
        }
      }

      _showStatus(errorMessage, isError: true);
    } finally {
      if (mounted) setState(() => _isProcessingPayment = false);
    }
  }

  // All UI build methods remain unchanged
  void _showStatus(String message, {required bool isError}) { if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade600,)); }
  @override Widget build(BuildContext context) { return Scaffold(appBar: AppBar(leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => _isProcessingPayment ? null : Navigator.of(context).pop()), backgroundColor: const Color(0xFF193C8D), title: const Text('Final Step: Subscription', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), elevation: 1,), backgroundColor: Colors.grey[100], body: Center(child: _buildBody()),); }
  Widget _buildBody() { if (_isLoadingConfig) { return const Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(), SizedBox(height: 16), Text("Fetching subscription plans...")]); } if (_configError != null || _subscriptionPlans.isEmpty) { return Padding(padding: const EdgeInsets.all(32.0), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [ const Icon(Icons.error_outline, color: Colors.red, size: 50), const SizedBox(height: 16), Text(_configError ?? "No subscription plans available.", textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)), const SizedBox(height: 20), ElevatedButton.icon(icon: const Icon(Icons.refresh), label: const Text("Try Again"), onPressed: _fetchConfig,), ]),); } return _isProcessingPayment ? _buildProcessingState() : _buildPaymentPageContent(); }
  Widget _buildProcessingState() { return Padding(padding: const EdgeInsets.symmetric(horizontal: 32.0), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [ const Icon(Icons.shield_outlined, color: Color(0xFF193C8D), size: 60), const SizedBox(height: 20), const Text('Connecting to Secure Gateway', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center), const SizedBox(height: 12), const Text('Please do not close the app.', style: TextStyle(fontSize: 14, color: Colors.grey), textAlign: TextAlign.center), const SizedBox(height: 30), const CircularProgressIndicator(), const SizedBox(height: 30), AnimatedOpacity(opacity: _showCancelOption ? 1.0 : 0.0, duration: const Duration(milliseconds: 500), child: _showCancelOption ? OutlinedButton(onPressed: _cancelPaymentAttempt, child: const Text('Cancel')) : const SizedBox(height: 48),), ]),); }
  Widget _buildPaymentPageContent() { return SingleChildScrollView(padding: const EdgeInsets.all(16.0), child: Column(children: [ const SizedBox(height: 20), Icon(Icons.workspace_premium_outlined, size: 70, color: Colors.green.shade700), const SizedBox(height: 16), const Text('Choose Your Plan', textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87)), const SizedBox(height: 8), Text('Select a subscription to verify your documents and list your profile.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey.shade700)), const SizedBox(height: 30), _buildSubscriptionCard(), const SizedBox(height: 30), SizedBox(width: double.infinity, height: 50, child: ElevatedButton.icon(icon: const Icon(Icons.payment, color: Colors.white), label: Text(_selectedPlan == null ? 'Select a Plan' : 'Pay ₹${_selectedPlan!.price.toStringAsFixed(2)} & Submit', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)), onPressed: _selectedPlan == null ? null : _startPayment, style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade600, disabledBackgroundColor: Colors.grey.shade400, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),),), ]),); }
  Widget _buildSubscriptionCard() { return Card(elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), child: Padding(padding: const EdgeInsets.all(16.0), child: Column(children: [ const Text('SUBSCRIPTION DETAILS', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black54)), const SizedBox(height: 16), DropdownButtonFormField<SubscriptionPlan>(value: _selectedPlan, items: _subscriptionPlans.map((plan) { return DropdownMenuItem<SubscriptionPlan>(value: plan, child: Text('${plan.name} - ₹${plan.price.toStringAsFixed(2)}')); }).toList(), onChanged: (SubscriptionPlan? newValue) { setState(() => _selectedPlan = newValue); }, decoration: const InputDecoration(labelText: 'Select Plan', border: OutlineInputBorder(), prefixIcon: Icon(Icons.card_membership)),), const Divider(height: 32), _buildSummaryRow('Total Amount Payable', _selectedPlan == null ? '₹--.--' : '₹${_selectedPlan!.price.toStringAsFixed(2)}', isTotal: true,), ]),),); }
  Widget _buildSummaryRow(String title, String amount, {bool isTotal = false}) { return Padding(padding: const EdgeInsets.symmetric(vertical: 4.0), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [ Text(title, style: TextStyle(fontSize: isTotal ? 18 : 16, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, color: Colors.black87)), Text(amount, style: TextStyle(fontSize: isTotal ? 18 : 16, fontWeight: isTotal ? FontWeight.bold : FontWeight.w500, color: Colors.black87)), ]),); }
}