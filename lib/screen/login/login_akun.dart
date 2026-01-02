import 'package:appbaby/screen/bottom_navbar.dart';
import 'package:appbaby/screen/login/daftar_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttericon/font_awesome5_icons.dart';
import 'package:fluttericon/font_awesome_icons.dart';

class LoginAkun extends StatefulWidget {
  const LoginAkun({super.key});

  @override
  State<LoginAkun> createState() => _LoginAkunState();
}

class _LoginAkunState extends State<LoginAkun> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  // Fungsi Login
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const BottomNavbar()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'user-not-found':
          message = 'Email belum terdaftar.';
          break;
        case 'wrong-password':
          message = 'Password salah.';
          break;
        case 'invalid-email':
          message = 'Email tidak valid.';
          break;
        case 'user-disabled':
          message = 'Akun dinonaktifkan.';
          break;
        default:
          message = 'Gagal login: ${e.message}';
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Fungsi Lupa Password
  Future<void> _lupaPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan email yang valid terlebih dahulu.')),
      );
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Link reset password telah dikirim ke email Anda.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengirim email reset.')),
        );
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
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
                Text("Hello", style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                SizedBox(width: 6),
                Text("Semua!!", style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Color.fromARGB(255, 143, 91, 254))),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              "Masuk untuk melanjutkan..",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey),
            ),
            const SizedBox(height: 40),

            // Email Field
            Blokregister(
              controller: _emailController,
              icon: FontAwesome.mail_alt,
              name: "Email",
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) return 'Masukkan email';
                if (!value.contains('@')) return 'Email tidak valid';
                return null;
              },
            ),
            const SizedBox(height: 15),

            // Password Field
            Blokregister(
              controller: _passwordController,
              icon: FontAwesome5.lock,
              name: "Password",
              obscureText: _obscurePassword,
              isPassword: true,
              onTogglePassword: () => setState(() => _obscurePassword = !_obscurePassword),
              validator: (value) => value!.length < 6 ? 'Password minimal 6 karakter' : null,
            ),
            const SizedBox(height: 10),

            // Lupa Password
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: _lupaPassword,
                child: const Text(
                  "Lupa Password?",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Tombol Masuk
            GestureDetector(
              onTap: _isLoading ? null : _login,
              child: Container(
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _isLoading ? Colors.grey : const Color.fromARGB(255, 143, 91, 254),
                  borderRadius: const BorderRadius.all(Radius.circular(50)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Masuk",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
              ),
            ),
            const SizedBox(height: 20),

            // Belum punya akun?
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Belum punya akun?", style: TextStyle(fontSize: 14, color: Colors.grey)),
                const SizedBox(width: 5),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DaftarPage())),
                  child: const Text(
                    "Daftar",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color.fromARGB(255, 143, 91, 254)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Login dengan Facebook (opsional)
            Container(
              height: 50,
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 59, 89, 152),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(FontAwesome.facebook_squared, color: Colors.white, size: 22),
                  SizedBox(width: 10),
                  Text("Masuk Dengan Facebook", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Login dengan Google (opsional)
            Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(FontAwesome.google, color: Colors.red, size: 22),
                  SizedBox(width: 10),
                  Text("Masuk Dengan Google", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              "Coba dengan akun lain",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color.fromARGB(255, 39, 58, 154)),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

// Update Blokregister untuk login
class Blokregister extends StatelessWidget {
  const Blokregister({
    super.key,
    this.icon,
    this.name,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.isPassword = false,
    this.onTogglePassword,
    this.validator,
  });

  final IconData? icon;
  final String? name;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool isPassword;
  final VoidCallback? onTogglePassword;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Icon(icon ?? FontAwesome5.user, size: 22, color: Colors.grey[600]),
          const SizedBox(width: 15),
          Expanded(
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              obscureText: obscureText,
              decoration: InputDecoration(
                hintText: name,
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.grey[500]),
                suffixIcon: isPassword
                    ? IconButton(
                        icon: Icon(obscureText ? Icons.visibility_off : Icons.visibility, size: 20),
                        onPressed: onTogglePassword,
                      )
                    : null,
              ),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              validator: validator,
            ),
          ),
        ],
      ),
    );
  }
}