import 'package:fe/pages/pembeli/home.dart';
import 'package:fe/pages/admin/home.dart';
import 'package:fe/pages/penjual/addPro.dart';
import 'package:fe/pages/penjual/home.dart';
import 'package:fe/pages/auth/login.dart';
import 'package:fe/pages/auth/register.dart';
import 'package:fe/pages/penjual/order.dart';
import 'package:fe/service/api.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      routes: {
        "/AuthGate": (context) => const AuthGate(),
        "/login": (context) => const LoginPage(),
        "/register": (context) => const RegisterPage(),
        "/home": (context) => const HomePage(),
        "/add-product": (context) => const AddProductPage(),
      },
      theme: ThemeData(),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<Map<String, dynamic>> _userData;

  @override
  void initState() {
    super.initState();
    _userData = ApiServices.getUserData();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _userData,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Failed to load account data'),
            ),
          );
        }

        final data = snapshot.data ?? {};
        final token = data['token'];
        final role = data['role'];

        if (token == null || token.toString().isEmpty) {
          return const LoginPage();
        }

        if (role == 'Admin') {
          return const HomeAdmin();
        }

        if (role == 'Penjual') {
          return const HomePenjual();
        }

        if (role == 'Pembeli') {
          return const HomePage();
        }

        return const Scaffold(
          body: Center(
            child: Text('Role account not recognized'),
          ),
        );
      },
    );
  }
}
