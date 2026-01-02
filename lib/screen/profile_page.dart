import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttericon/elusive_icons.dart';
import 'package:fluttericon/font_awesome5_icons.dart';
import 'package:fluttericon/font_awesome_icons.dart';
import 'package:fluttericon/typicons_icons.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  bool _isPressed = false;
  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          setState(() {
            userData = doc.data();
            isLoading = false;
          });
        } else {
          setState(() => isLoading = false);
        }
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 138, 118, 239),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Kidmoon",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Foto Profil
                  Container(
                    margin: const EdgeInsets.only(bottom: 30),
                    height: 100,
                    width: 100,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(100)),
                      color: Colors.white,
                    ),
                    child: const Icon(
                      Typicons.user,
                      size: 50,
                      color: Colors.grey,
                    ),
                  ),

                  // Card Profil
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 30,
                      horizontal: 20,
                    ),
                    height: MediaQuery.of(context).size.height * 0.5,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                      color: Colors.white,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Nama (Username)
                        _buildProfileRow(
                          icon: Typicons.user,
                          name: "Nama",
                          value: userData?['username'] ?? 'Belum diisi',
                        ),
                        const SizedBox(height: 30),

                        // Nama Bayi
                        _buildProfileRow(
                          icon: FontAwesome5.baby,
                          name: "Nama Bayi",
                          value: userData?['nama_bayi'] ?? 'Belum diisi',
                        ),
                        const SizedBox(height: 30),

                        // No Telepon
                        _buildProfileRow(
                          icon: Elusive.phone,
                          name: "No Telepon",
                          value: userData?['phone'] ?? 'Belum diisi',
                        ),
                        const SizedBox(height: 30),

                        // Email
                        _buildProfileRow(
                          icon: FontAwesome.mail_alt,
                          name: "Email",
                          value: userData?['email'] ?? 'Belum diisi',
                        ),
                        const Spacer(),

                        // Tombol Edit
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            GestureDetector(
                              onTapDown: (_) =>
                                  setState(() => _isPressed = true),
                              onTapUp: (_) =>
                                  setState(() => _isPressed = false),
                              onTapCancel: () =>
                                  setState(() => _isPressed = false),
                              onTap: () {
                                // TODO: Buka halaman edit profil
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Fitur Edit Profil (coming soon)",
                                    ),
                                  ),
                                );
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                alignment: Alignment.center,
                                height: 40,
                                width: 120,
                                decoration: BoxDecoration(
                                  color: _isPressed
                                      ? Colors.red
                                      : Colors.transparent,
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(12),
                                  ),
                                  border: Border.all(
                                    width: 2.0,
                                    color: Colors.red,
                                  ),
                                ),
                                child: Text(
                                  "Edit",
                                  style: TextStyle(
                                    fontSize: 20.0,
                                    fontWeight: FontWeight.bold,
                                    color: _isPressed
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileRow({
    required IconData icon,
    required String name,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          margin: const EdgeInsets.only(right: 20),
          height: 50,
          width: 50,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            color: Colors.black,
          ),
          child: Icon(icon, size: 24.0, color: Colors.white),
        ),
        Expanded(
          child: deskrip(name: name, ket: value),
        ),
      ],
    );
  }
}

// Widget deskrip tetap sama
class deskrip extends StatelessWidget {
  const deskrip({super.key, this.name, this.ket});

  final String? name;
  final String? ket;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name ?? 'Name',
          style: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold),
        ),
        Text(
          ket ?? 'Keterangan',
          style: const TextStyle(fontSize: 15.0, fontWeight: FontWeight.w400),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ],
    );
  }
}
