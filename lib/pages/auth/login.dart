import 'package:fe/pages/admin/home.dart';
import 'package:fe/pages/penjual/home.dart';
import 'package:flutter/material.dart';
import '../../service/api.dart';
import '../pembeli/home.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool rememberMe = true;
  bool obscurePassword = true;
  bool isLoading = false;

  static const Color cocoaRose = Color(0xFF684F48);
  static const Color winterMist = Color(0xFFD6E9ED);
  static const Color silverveil = Color(0xFF93A8AD);
  static const Color creamyOat = Color(0xFFF9E7C7);

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    FocusScope.of(context).unfocus();

    if (usernameController.text.trim().isEmpty || passwordController.text.isEmpty) {
      _showError("Username dan Password wajib diisi!");
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await ApiServices.post("/auth/login", {
        "username": usernameController.text.trim(),
        "password": passwordController.text,
      });

      await ApiServices.saveToken(response['data']['token']);

      final user = response['data']['user'];
      await ApiServices.saveUserData(
        id: int.parse(user['id'].toString()),
        username: user['username'].toString(),
        email: user['email'].toString(),
        role: user['role'].toString(),
        status: user['status'].toString(),
        imageUrl: user['imageUrl']?.toString(),
      );

      if (mounted) {
        final String userRole = user['role'].toString();
        if (userRole == "Admin") {
          _navigateTo(const HomeAdmin());
        } else if (userRole == "Penjual") {
          _navigateTo(const HomePenjual());
        } else {
          _navigateTo(const HomePage());
        }
      }
    } catch (e) {
      _showError("Login Gagal: ${e.toString().replaceAll("Exception: ", "")}");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _navigateTo(Widget page) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [creamyOat, Colors.white],
          ),
        ),
        child: Stack(
          children: [
            _buildHeaderImage(context),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.34,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  _buildFormContainer(),
                  const SizedBox(height: 24), 
                  const Text(
                    '© 2026 WearLoop. All rights reserved.',
                    style: TextStyle(
                      color: silverveil,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderImage(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.50,
      width: double.infinity,
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/image/login2wear.jpg'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Color.fromARGB(255, 143, 130, 130),
                  BlendMode.darken,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 120,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, creamyOat],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormContainer() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: cocoaRose.withOpacity(0.1),
            blurRadius: 8,
            spreadRadius: 5,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text(
              'Welcome Back!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: cocoaRose),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Login and explore your style.',
              style: TextStyle(fontSize: 11, color: silverveil),
            ),
          ),
          const SizedBox(height: 15),
          _buildLabel('Username'),
          const SizedBox(height: 4),
          _buildTextField(
            controller: usernameController,
            hint: 'Enter username',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 10),
          _buildLabel('Password'),
          const SizedBox(height: 4),
          _buildPasswordField(),
          const SizedBox(height: 8),
          _buildActionRow(),
          const SizedBox(height: 12),
          _buildLoginButton(),
          const SizedBox(height: 15),
          _buildRegisterRow(),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cocoaRose),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.text,
      style: const TextStyle(fontSize: 12, color: cocoaRose),
      decoration: _inputDecoration(hint: hint, icon: icon),
    );
  }

  Widget _buildPasswordField() {
    return TextField(
      controller: passwordController,
      obscureText: obscurePassword,
      style: const TextStyle(fontSize: 12, color: cocoaRose),
      decoration: _inputDecoration(
        hint: 'Enter password',
        icon: Icons.lock_outline,
        suffix: IconButton(
          iconSize: 18,
          padding: EdgeInsets.zero,
          onPressed: () => setState(() => obscurePassword = !obscurePassword),
          icon: Icon(
            obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: silverveil,
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12, color: silverveil.withOpacity(0.7)),
      prefixIcon: Icon(icon, color: silverveil, size: 18),
      suffixIcon: suffix,
      filled: true,
      fillColor: winterMist,
      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildActionRow() {
    return Row(
      children: [
        SizedBox(
          height: 35,
          width: 20,
          child: Checkbox(
            value: rememberMe,
            activeColor: cocoaRose,
            checkColor: creamyOat,
            onChanged: (value) => setState(() => rememberMe = value!),
          ),
        ),
        const SizedBox(width: 6),
        const Text('Remember Me', style: TextStyle(color: cocoaRose, fontSize: 11)),
        const Spacer(),
        TextButton(
          onPressed: () {},
          style: TextButton.styleFrom(
            minimumSize: Size.zero,
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Forgot Password?', style: TextStyle(color: silverveil, fontSize: 11)),
        ),
      ],
    );
  }

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: ElevatedButton(
        onPressed: isLoading ? null : login,
        style: ElevatedButton.styleFrom(
          backgroundColor: cocoaRose,
          foregroundColor: creamyOat,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: isLoading
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(color: creamyOat, strokeWidth: 2),
              )
            : const Text('Login', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildRegisterRow() {
    return Center(
      child: GestureDetector(
        onTap: () => Navigator.pushReplacementNamed(context, '/register'),
        child: RichText(
          text: const TextSpan(
            text: "Don't have an account? ",
            style: TextStyle(color: silverveil, fontSize: 11),
            children: [
              TextSpan(
                text: 'Sign Up', 
                style: TextStyle(color: cocoaRose, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}