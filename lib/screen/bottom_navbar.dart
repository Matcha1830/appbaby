import 'package:appbaby/screen/home_page.dart';
import 'package:appbaby/screen/music_page.dart';
import 'package:appbaby/screen/profile_page.dart';
import 'package:flutter/material.dart';

class BottomNavbar extends StatefulWidget {
  const BottomNavbar({super.key});

  @override
  State<BottomNavbar> createState() => _BottomNavbarState();
}

class _BottomNavbarState extends State<BottomNavbar> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    print('HomePage: Disposing PageController');
    _pageController.dispose();
    super.dispose();
  }

  void _onTap(int index) {
    _pageController.jumpToPage(index);
    if (mounted) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final bool isSelected = _currentIndex == index;

    return GestureDetector(
      onTap: () => _onTap(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.translate(
            offset: isSelected ? const Offset(0, -13) : const Offset(0, 0),
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: isSelected
                  ? BoxDecoration(
                      color: Colors.deepPurple.shade700,
                      borderRadius: BorderRadius.circular(12),
                    )
                  : null,
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      icon,
                      size: isSelected ? 30 : 27,
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                    const SizedBox(height: 5.0),
                    if (isSelected)
                      Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 138, 118, 239),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          if (mounted) {
            setState(() {
              _currentIndex = index;
            });
          }
        },
        children: const [HomePage(), Musicpage(), Profile()],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 35),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              spreadRadius: 3,
              blurRadius: 10,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildNavItem(
              icon: Icons.grid_view_rounded,
              label: 'Home',
              index: 0,
            ),
            _buildNavItem(
              icon: Icons.music_note_rounded,
              label: 'Music',
              index: 1,
            ),
            _buildNavItem(icon: Icons.person, label: 'Profile', index: 2),
          ],
        ),
      ),
    );
  }
}
