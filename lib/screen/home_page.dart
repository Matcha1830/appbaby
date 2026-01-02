import 'package:appbaby/providers/music_provider.dart';
import 'package:appbaby/widgets/camera_stream_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePage extends StatelessWidget {
  // Ubah ke Stateless karena state di provider
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 248, 247, 252),
      body: Stack(
        children: [
          // Background
          Container(
            height: MediaQuery.of(context).size.height * 0.50,
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color.fromARGB(255, 138, 118, 239),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(100),
                bottomRight: Radius.circular(100),
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Header (Kidmoon & Greeting)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        textAlign: TextAlign.center,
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

                // Greeting dan Avatar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Hello",
                          style: TextStyle(
                            fontSize: 20.0,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          "Nabila Safitra",
                          style: TextStyle(
                            fontSize: 20.0,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      height: 80,
                      width: 80,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(100.0)),
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 50,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25.0),

                // BLOK UTAMA (VIDEO & KONTROL)
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey,
                        spreadRadius: 1,
                        blurRadius: 3,
                        offset: Offset(0, 0.6),
                      ),
                    ],
                    color: Colors.white,
                  ),
                  child: Column(
                    children: [
                      // Reusable Camera Widget (Gunakan provider)
                      const CameraStreamWidget(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.only(top: 10, left: 20, right: 20),
              height: 120,
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 78, 75, 103),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Consumer<MusicProvider>(
                builder: (context, provider, child) {
                  final bool isPlaying = provider.isPlaying;
                  final String? currentSong = provider.currentPlaying;

                  return Column(
                    children: [
                      Row(
                        children: [
                          // Ikon musik (opsional, bisa diganti avatar lagu nanti)
                          const Icon(
                            Icons.music_note,
                            color: Colors.white70,
                            size: 28,
                          ),
                          const SizedBox(width: 12),

                          // Nama lagu
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  currentSong ??
                                      (provider.isMusicOn
                                          ? "Memuat..."
                                          : "Pilih lagu"),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                                if (currentSong == null && !provider.isMusicOn)
                                  const Text(
                                    "Musik dimatikan",
                                    style: TextStyle(
                                      color: Colors.white60,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          // Tombol Play / Pause
                          IconButton(
                            icon: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                isPlaying
                                    ? Icons.pause_circle_filled
                                    : Icons.play_circle_filled,
                                key: ValueKey<bool>(isPlaying),
                                color: Colors.white,
                                size: 42,
                              ),
                            ),
                            onPressed: () {
                              if (isPlaying) {
                                provider.stopMusic();
                              } else {
                                if (currentSong != null) {
                                  provider.playMusic(currentSong);
                                } else if (provider.musicList.isNotEmpty) {
                                  provider.playMusic(provider.musicList.first);
                                }
                                // Jika kosong, biarkan saja (tidak error)
                              }
                            },
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.volume_down,
                            color: Colors.white70,
                            size: 20.0,
                          ),
                          Expanded(
                            child: Slider(
                              value: provider.volume.toDouble(),
                              min: 0,
                              max: 100,
                              divisions: 100,
                              activeColor: Colors.white,
                              inactiveColor: Colors.white30,
                              onChanged: (value) {
                                provider.setVolume(value.toInt());
                              },
                            ),
                          ),
                          const Icon(
                            Icons.volume_up,
                            color: Colors.white70,
                            size: 20.0,
                          ),
                          Text(
                            "${provider.volume}%",
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12.0,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
