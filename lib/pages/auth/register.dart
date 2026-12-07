import 'package:fe/pages/penjual/home.dart';
import 'package:flutter/material.dart';
import '../../service/api.dart';
import '../pembeli/home.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();

  String? selectedRole = 'Pembeli';
  bool obscurePassword = true;
  bool isLoading = false;

  static const Color cocoaRose = Color(0xFF684F48);
  static const Color winterMist = Color(0xFFD6E9ED);
  static const Color silverveil = Color(0xFF93A8AD);
  static const Color creamyOat = Color(0xFFF9E7C7);

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> register() async {
    FocusScope.of(context).unfocus();

    if (usernameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty ||
        phoneController.text.trim().isEmpty) {
      _showError("Semua data wajib diisi!");
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await ApiServices.post("/auth/register", {
        "username": usernameController.text.trim(),
        "email": emailController.text.trim(),
        "password": passwordController.text,
        "phone": phoneController.text.trim(),
        "role": selectedRole,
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

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Registrasi berhasil!"),
          backgroundColor: Colors.green,
        ),
      );

      await Future.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;

      final String userRole = user['role'].toString();

      if (userRole == "Penjual") {
        _navigateTo(const HomePenjual());
      } else {
        _navigateTo(const HomePage());
      }
    } catch (e) {
      _showError("Registrasi Gagal: ${e.toString().replaceAll("Exception: ", "")}");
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
              top: MediaQuery.of(context).size.height * 0.22,
              left: 0,
              right: 0,
              child: _buildFormContainer(),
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
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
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
              'Create New Account',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: cocoaRose,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              'Join Wearloop and explore your style.',
              style: TextStyle(
                fontSize: 11,
                color: silverveil.withOpacity(0.9),
              ),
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
          _buildLabel('Email'),
          const SizedBox(height: 4),
          _buildTextField(
            controller: emailController,
            hint: 'Enter email',
            icon: Icons.email_outlined,
            isEmail: true,
          ),
          const SizedBox(height: 10),
          _buildLabel('Password'),
          const SizedBox(height: 4),
          _buildPasswordField(),
          const SizedBox(height: 10),
          _buildLabel('No HP'),
          const SizedBox(height: 4),
          _buildTextField(
            controller: phoneController,
            hint: 'Enter phone number',
            icon: Icons.phone_outlined,
            isPhone: true,
          ),
          const SizedBox(height: 10),
          _buildLabel('Register As'),
          const SizedBox(height: 4),
          _buildRoleDropdown(),
          const SizedBox(height: 20),
          _buildSubmitButton(),
          const SizedBox(height: 15),
          _buildLoginRow(),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: cocoaRose,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isEmail = false,
    bool isPhone = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isEmail
          ? TextInputType.emailAddress
          : (isPhone ? TextInputType.phone : TextInputType.text),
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
          onPressed: () {
            setState(() => obscurePassword = !obscurePassword);
          },
          icon: Icon(
            obscurePassword
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: silverveil,
          ),
        ),
      ),
    );
  }

  Widget _buildRoleDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedRole,
      style: const TextStyle(fontSize: 12, color: cocoaRose),
      decoration: _inputDecoration(
        hint: 'Pilih Role',
        icon: Icons.badge_outlined,
      ),
      items: const [
        DropdownMenuItem(
          value: 'Pembeli',
          child: Text('Pembeli'),
        ),
        DropdownMenuItem(
          value: 'Penjual',
          child: Text('Penjual'),
        ),
      ],
      onChanged: (value) {
        setState(() => selectedRole = value);
      },
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 12,
        color: silverveil.withOpacity(0.7),
      ),
      prefixIcon: Icon(icon, color: silverveil, size: 18),
      suffixIcon: suffix,
      filled: true,
      fillColor: winterMist,
      contentPadding: const EdgeInsets.symmetric(
        vertical: 10,
        horizontal: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: ElevatedButton(
        onPressed: isLoading ? null : register,
        style: ElevatedButton.styleFrom(
          backgroundColor: cocoaRose,
          foregroundColor: creamyOat,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  color: creamyOat,
                  strokeWidth: 2,
                ),
              )
            : const Text(
                'Register',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildLoginRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account?',
          style: TextStyle(
            color: silverveil.withOpacity(0.9),
            fontSize: 11,
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/login');
          },
          style: TextButton.styleFrom(
            minimumSize: Size.zero,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Login',
            style: TextStyle(
              color: cocoaRose,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}