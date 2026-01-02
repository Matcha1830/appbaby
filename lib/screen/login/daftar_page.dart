import 'package:appbaby/screen/login/login_akun.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttericon/font_awesome5_icons.dart';
import 'package:fluttericon/font_awesome_icons.dart';

class DaftarPage extends StatefulWidget {
  const DaftarPage({super.key});

  @override
  State<DaftarPage> createState() => _DaftarPageState();
}

class _DaftarPageState extends State<DaftarPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _namaBayiController = TextEditingController();

  bool _isLoading = false;

  // Fungsi Daftar Akun
  Future<void> _daftarAkun() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      await FirebaseFirestore.instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .set({
        'username': _usernameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'nama_bayi': '', // sementara kosong, bisa diisi nanti
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Opsional: Update display name
      await FirebaseAuth.instance.currentUser?.updateDisplayName(_usernameController.text.trim());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Akun berhasil dibuat! Silakan login.")),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginAkun()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'weak-password':
          message = 'Password terlalu lemah.';
          break;
        case 'email-already-in-use':
          message = 'Email sudah digunakan.';
          break;
        case 'invalid-email':
          message = 'Email tidak valid.';
          break;
        default:
          message = 'Gagal mendaftar: ${e.message}';
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
    
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _namaBayiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 237, 237, 237),
      ),
      backgroundColor: const Color.fromARGB(255, 237, 237, 237),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Row(
              children: [
                Text("Buat", style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                SizedBox(width: 6),
                Text("Akun", style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Color.fromARGB(255, 143, 91, 254))),
              ],
            ),
            const SizedBox(height: 10),
            const Text("Masukkan data Anda di bawah ini"),
            const Text("untuk membuat akun baru."),
            const SizedBox(height: 30),

            // Form Fields
            Blokregister(
              controller: _usernameController,
              name: "Username",
              validator: (value) => value!.isEmpty ? 'Masukkan username' : null,
            ),
            const SizedBox(height: 15),
            Blokregister(
              controller: _emailController,
              icon: FontAwesome.mail_alt,
              name: "Email",
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value!.isEmpty) return 'Masukkan email';
                if (!value.contains('@')) return 'Email tidak valid';
                return null;
              },
            ),
            const SizedBox(height: 15),
            Blokregister(
              controller: _phoneController,
              icon: FontAwesome5.phone,
              name: "Nomor Telepon",
              keyboardType: TextInputType.phone,
              validator: (value) => value!.length < 10 ? 'Nomor terlalu pendek' : null,
            ),
            const SizedBox(height: 15),
            Blokregister(
              controller: _passwordController,
              icon: FontAwesome5.lock,
              name: "Kata Sandi",
              obscureText: true,
              validator: (value) => value!.length < 6 ? 'Minimal 6 karakter' : null,
            ),
            const SizedBox(height: 15),
            Blokregister(
              controller: _confirmPasswordController,
              icon: FontAwesome5.lock,
              name: "Konfirmasi Kata Sandi",
              obscureText: true,
              validator: (value) {
                if (value != _passwordController.text) return 'Password tidak cocok';
                return null;
              },
            ),
            const SizedBox(height: 30),

            // Tombol Daftar
            GestureDetector(
              onTap: _isLoading ? null : _daftarAkun,
              child: Container(
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _isLoading ? Colors.grey : const Color.fromARGB(255, 143, 91, 254),
                  borderRadius: const BorderRadius.all(Radius.circular(20)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Daftar",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// Update Blokregister agar bisa pakai controller & validator
class Blokregister extends StatelessWidget {
  const Blokregister({
    super.key,
    this.icon,
    this.name,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.validator,
  });

  final IconData? icon;
  final String? name;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      height: 56,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Row(
        children: [
          Icon(icon ?? FontAwesome5.user, size: 23.0, color: Colors.grey),
          const SizedBox(width: 20.0),
          Expanded(
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              obscureText: obscureText,
              decoration: InputDecoration(
                hintText: name ?? "NAMA",
                border: InputBorder.none,
                hintStyle: const TextStyle(color: Colors.grey),
              ),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.black,
              ),
              validator: validator,
            ),
          ),
        ],
      ),
    );
  }
}