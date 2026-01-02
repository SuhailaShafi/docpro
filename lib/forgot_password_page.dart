import 'dart:convert';
import 'package:docpro/login_page.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:docpro/reset_password_page.dart'; // We will create this next

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  _ForgotPasswordPageState createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;

  Future<void> _sendResetOtp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("https://receptionist.askmydok.com/app_backend/request_password_resets.php"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': _emailController.text}),
      );

      final responseData = jsonDecode(response.body);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(responseData['message'])));

        if (response.statusCode == 200) {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => ResetPasswordPage(email: _emailController.text),
          ));
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('An error occurred: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Align(alignment: Alignment.topLeft,
                  child: const Text('Forgot Password',
                    style: TextStyle(fontSize: 35,
                        fontWeight: FontWeight.bold),
                  )),
              SizedBox(height: 120,),
              const Text('Enter your email to receive a password reset OTP', textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
              const SizedBox(height: 60),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  filled: true,
                  fillColor:  Color.fromRGBO(17, 70, 203, 0.2),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black , style: BorderStyle.solid),
                    borderRadius: BorderRadius.all(Radius.circular(15)),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) => (value == null || !value.contains('@')) ? 'Enter a valid email' : null,
              ),
              const SizedBox(height: 30),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromRGBO(17, 70, 203, 0.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(20))
                ),
                onPressed: _sendResetOtp,
                child: const Text('Send OTP' , style: TextStyle(color: Colors.white ,  ),),
              ),
              SizedBox(height: 20),
              InkWell(onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=> LoginPage())),
                  child: Text("back to login" ,
                    style: TextStyle(color: Colors.blue , fontSize: 16),)),
            ],
          ),
        ),
      ),
    );
  }
}