import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _apiService = ApiService();

  // -----------------------------------------------------------
  // Fungsi menampilkan Loading Overlay
  // -----------------------------------------------------------
  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // User tidak bisa klik di luar
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  // -----------------------------------------------------------
  // Fungsi Login
  // -----------------------------------------------------------
  Future<void> _doLogin() async {
    // Tampilkan overlay loading
    _showLoadingDialog();

    try {
      final response = await _apiService.login(
        _emailController.text, 
        _passwordController.text,
      );

      // Tutup loading overlay
      if (mounted) Navigator.pop(context);

      if (!mounted) return;

      if (response.status) {
        // Simpan Token
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', response.token);

        // Navigasi ke halaman Produk
        Navigator.pushReplacementNamed(context, '/produk');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.token)),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context); // Tutup overlay jika error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login Toko')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _doLogin, 
                child: const Text('Masuk'),
              ),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/registrasi'),
                child: const Text('Belum punya akun? Daftar'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
