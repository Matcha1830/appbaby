import 'package:appbaby/screen/login/login_page.dart';
import 'package:flutter/material.dart';

class Startpage extends StatefulWidget {
  const Startpage({super.key});

  @override
  State<Startpage> createState() => _StartpageState();
}

class _StartpageState extends State<Startpage> {
  bool _circleUp = false;

  void _startAnimationAndNavigate() {
    setState(() {
      _circleUp = true;
    });

    Future.delayed(const Duration(milliseconds: 200), () {
      Navigator.pushReplacement(context, _createRoute());
    });
  }

// Fungsi untuk membuat animasi rute
  Route _createRoute() {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 1300),
      pageBuilder: (context, animation, secondaryAnimation) =>
          const Loginpage(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // Gabungan Fade dan Slide Up
        final slide = Tween<Offset>( 
          begin: const Offset(0, 1), // dari bawah
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOut,
        ));

        final fade = Tween<double>(
          begin: 0,
          end: 1,
        ).animate(animation);

        return SlideTransition(
          position: slide,
          child: FadeTransition(
            opacity: fade,
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Lingkaran ungu animasi
          AnimatedPositioned(
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeInOut,
            bottom: _circleUp ? height : 0,
            left: 0,
            right: 0,
            height: height * 0.3,
            child: Container(
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 138, 118, 239),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.elliptical(400, 280),
                  topRight: Radius.elliptical(400, 280),
                ),
              ),
            ),
          ),

          // Konten utama
          Column(
            children: [
              const SizedBox(height: 150),
              Center(
                child: Image.asset(
                  "assets/images/kartun_bg.png",
                  width: 244.0,
                  height: 195.0,
                  fit: BoxFit.fill,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Kidmoon",
                style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
              ),
              Container(
                width: MediaQuery.of(context).size.width * 0.6,
                padding: const EdgeInsets.only(top: 8),
                child: const Text(
                  "Alat pemantauan anak dalam kontrol aplikasi",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15.0,
                    color: Colors.grey,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),

              // Tombol "Ayo Mulai"
              GestureDetector(
                onTap: _startAnimationAndNavigate,
                child: Container(
                  alignment: Alignment.center,
                  margin: const EdgeInsets.only(bottom: 50),
                  height: height * 0.09,
                  width: MediaQuery.of(context).size.width * 0.84,
                  decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 26, 20, 56),
                    borderRadius: BorderRadius.all(Radius.circular(50)),
                  ),
                  child: const Text(
                    "Ayo Mulai",
                    style: TextStyle(
                      fontSize: 20.0,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
