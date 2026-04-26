import 'package:citizen_reporter/views/pages/home_page.dart';
import 'package:citizen_reporter/services/auth_service.dart'; 
import 'package:citizen_reporter/views/pages/terms_of_service.dart';
import 'package:citizen_reporter/views/pages/privacy_policy.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  bool _hasAgreed = false; 
  bool _isLoading = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 10),
              const Icon(Icons.security, size: 60, color: Color(0xFFE53935)),
              const SizedBox(height: 12),
              const Text(
                "CIVIC WATCH",
                style: TextStyle(
                  fontSize: 26, 
                  fontWeight: FontWeight.bold, 
                  letterSpacing: 2,
                  color: Colors.white
                ),
              ),
              const Text(
                "Community Incident Reporting",
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 32),
              
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D21),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Create Account", 
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Join the responder network to report incidents.",
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 28),
                    
                    _buildInputLabel("FULL NAME"),
                    _buildInputField(
                      hint: "Officer Miller", 
                      icon: Icons.person_outline, 
                      controller: _nameController
                    ),
                    
                    const SizedBox(height: 18),
                    
                    _buildInputLabel("EMAIL ADDRESS"),
                    _buildInputField(
                      hint: "miller@civicwatch.gov", 
                      icon: Icons.email_outlined, 
                      controller: _emailController
                    ),
                    
                    const SizedBox(height: 18),
                    
                    _buildInputLabel("PASSWORD"),
                    _buildInputField(
                      hint: "********", 
                      icon: Icons.lock_outline, 
                      isPassword: true, 
                      controller: _passwordController
                    ),
                    
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        SizedBox(
                          height: 24,
                          width: 24,
                          child: Checkbox(
                            value: _hasAgreed,
                            activeColor: const Color(0xFFE53935),
                            checkColor: Colors.white,
                            side: const BorderSide(color: Colors.white24),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            onChanged: (val) {
                              setState(() {
                                _hasAgreed = val ?? false;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                         Expanded(
                          child: Text.rich(
                            TextSpan(
                              text: "I agree to the ",
                              style: TextStyle(color: Colors.grey, fontSize: 12),
                              children: [
                                TextSpan(
                                  text: "Terms ",
                                  style: TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.bold),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (context) => TermsOfService()),
                                      );
                                    },
                                ),
                                TextSpan(text: "& "),
                                TextSpan(
                                  text: "Privacy Policy",
                                  style: TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.bold),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (context) => PrivacyPolicy()),
                                      );
                                    },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 28),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE53935),
                          disabledBackgroundColor: Colors.white10,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        onPressed: (_hasAgreed && !_isLoading) ? _handleSignUp : null,
                        child: _isLoading 
                          ? const SizedBox(
                              height: 20, 
                              width: 20, 
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                            )
                          : const Text(
                              "Join the Watch",
                              style: TextStyle(
                                color: Colors.white, 
                                fontWeight: FontWeight.bold, 
                                fontSize: 16
                              ),
                            ),
                      ),
                    ),

                    const SizedBox(height: 24),
                    const Center(
                      child: Text(
                        "OR CONTINUE WITH", 
                        style: TextStyle(color: Colors.grey, fontSize: 10, letterSpacing: 1)
                      )
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(child: _buildSocialBtn(label: "Google", icon: Icons.g_mobiledata)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildSocialBtn(label: "Apple", icon: Icons.apple)),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text.rich(
                  TextSpan(
                    text: "Already have an account? ",
                    style: TextStyle(color: Colors.grey),
                    children: [
                      TextSpan(
                        text: "Log In",
                        style: TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSignUp() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    setState(() => _isLoading = true);

    final user = await AuthService().signUp(email, password);

    if (user != null) {
      await user.updateDisplayName(name);
      
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),
          (route) => false,
        );
      }
    } else {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sign up failed. Please check your details.")),
        );
      }
    }
  }

  Widget _buildSocialBtn({required String label, required IconData icon}) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF0F1113),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white70, 
          fontSize: 10, 
          fontWeight: FontWeight.bold, 
          letterSpacing: 1
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String hint, 
    required IconData icon, 
    required TextEditingController controller,
    bool isPassword = false
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.white24, size: 18),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
        filled: true,
        fillColor: const Color(0xFF0F1113),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE53935), width: 1),
        ),
      ),
    );
  }
}