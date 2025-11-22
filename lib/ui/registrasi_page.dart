import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegistrasiPage extends StatefulWidget {
  const RegistrasiPage({super.key});
  @override
  State<RegistrasiPage> createState() => _RegistrasiPageState();
}

class _RegistrasiPageState extends State<RegistrasiPage> {
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _konfirmasiPasswordController = TextEditingController(); // Konfirmasi Password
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
  // Fungsi Registrasi
  // -----------------------------------------------------------
  void _doRegistrasi() async {
    // Validasi password & konfirmasi password
    if (_passwordController.text != _konfirmasiPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password dan Konfirmasi Password tidak sama')),
      );
      return;
    }

    // Tampilkan loading overlay
    _showLoadingDialog();

    try {
      final response = await _apiService.registrasi(
        _namaController.text,
        _emailController.text,
        _passwordController.text,
      );

      // Tutup loading overlay
      if (mounted) Navigator.pop(context);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response.data)),
      );

      if (response.status) Navigator.pop(context); // Kembali ke Login jika sukses
    } catch (e) {
      // Tutup loading overlay jika error
      if (mounted) Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrasi')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(labelText: 'Nama'),
            ),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            TextField(
              controller: _konfirmasiPasswordController,
              decoration: const InputDecoration(labelText: 'Konfirmasi Password'),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _doRegistrasi,
              child: const Text('Daftar'),
            ),
          ],
        ),
      ),
    );
  }
}
