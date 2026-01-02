import 'package:appbaby/providers/music_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Musicpage extends StatelessWidget { // Ubah ke Stateless, state di provider
  const Musicpage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MusicProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: const Color.fromARGB(255, 248, 247, 252),
          body: Stack(
            children: [
              Container(
                height: MediaQuery.of(context).size.height * 0.50,
                width: double.infinity,
                decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 138, 118, 239),
                    borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(100),
                        bottomRight: Radius.circular(100))),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            textAlign: TextAlign.center,
                            "Kidmoon",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 28.0,
                                fontWeight: FontWeight.bold),
                          ),
                          // Indikator Koneksi MQTT
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Icon(
                              provider.isMqttConnected ? Icons.wifi : Icons.wifi_off,
                              color: provider.isMqttConnected
                                  ? Colors.lightGreenAccent
                                  : Colors.red,
                            ),
                          )
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(25),
                      height: MediaQuery.of(context).size.height * 0.64,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                        boxShadow: [
                          (BoxShadow(
                              color: Colors.grey,
                              spreadRadius: 1,
                              blurRadius: 3,
                              offset: Offset(0, 0.6)))
                        ],
                        color: Colors.white,
                      ),
                      child: SingleChildScrollView(
                        controller: ScrollController(),
                        child: Column(
                          children: [
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Music List",
                                  style: TextStyle(
                                      fontSize: 20.0, fontWeight: FontWeight.bold),
                                ),
                                Icon(
                                  Icons.add,
                                  size: 24.0,
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 12.0,
                            ),

                            // --- Logic Tampilan List/Loading/Error ---
                            if (provider.isLoading)
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(30.0),
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (provider.fetchError.isNotEmpty)
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Text(
                                    'Gagal memuat: ${provider.fetchError}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                ),
                              )
                            else if (provider.musicList.isEmpty)
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(20.0),
                                  child: Text(
                                    "Tidak ada lagu ditemukan. Cek folder music di RPi.",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.black54),
                                  ),
                                ),
                              )
                            else
                              ...provider.musicList.map((song) => listmusic(
                                    judul: song,
                                    isPlaying: provider.currentPlaying == song && provider.isPlaying,
                                    onPlayPause: () {
                                      if (provider.currentPlaying == song && provider.isPlaying) {
                                        provider.stopMusic();
                                      } else {
                                        provider.playMusic(song);
                                      }
                                    },
                                  )),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class listmusic extends StatelessWidget {
  const listmusic({
    super.key,
    required this.judul,
    required this.isPlaying,
    required this.onPlayPause,
  });

  final String judul;
  final bool isPlaying;
  final VoidCallback onPlayPause;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 25),
      height: MediaQuery.of(context).size.height * 0.10,
      width: double.infinity,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        color: Color.fromARGB(255, 168, 175, 181),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                child: Text(
                  judul,
                  style: const TextStyle(
                      fontSize: 18.0, fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                iconSize: 24.0,
                onPressed: onPlayPause,
              ),
            ],
          ),
        ],
      ),
    );
  }
}