import 'package:appbaby/providers/camera_provider.dart';
import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:provider/provider.dart';

class CameraStreamWidget extends StatelessWidget {
  const CameraStreamWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CameraViewModel>(
      builder: (context, vm, child) {
        final bool canToggle = vm.isConnected;

        return Column(
          children: [
            Container(
              width: double.infinity,
              height: 250,

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.black,
              ),

              child: vm.playerReady
                  ? Video(controller: vm.videoController)
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Kamera Mati',
                            style: TextStyle(color: Colors.grey, fontSize: 18),
                          ),
                          // ---------- STATUS ----------
                          Text(
                            vm.isConnected
                                ? 'MQTT: Terhubung'
                                : 'MQTT: Terputus',
                            style: TextStyle(
                              color: vm.isConnected ? Colors.green : Colors.red,
                              fontSize: 12,
                            ),
                          ),
                          if (vm.error != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                'Error: ${vm.error}',
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 16),

            const Text(
              'KAMERA',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),

            // ---------- TOGGLE ----------
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Switch(
                  value: vm.isStreaming,
                  onChanged: canToggle ? (v) => vm.toggleCamera(v) : null,
                ),
                const SizedBox(width: 8),
                Text(
                  vm.isStreaming ? 'ON' : 'OFF',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: vm.isStreaming ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // // ---------- STATUS ----------
            // Text(
            //   vm.isConnected ? 'MQTT: Terhubung' : 'MQTT: Terputus',
            //   style: TextStyle(
            //     color: vm.isConnected ? Colors.green : Colors.red,
            //     fontSize: 12,
            //   ),
            // ),
            // if (vm.error != null)
            //   Padding(
            //     padding: const EdgeInsets.only(top: 8),
            //     child: Text(
            //       'Error: ${vm.error}',
            //       style: const TextStyle(color: Colors.red),
            //     ),
            //   ),
          ],
        );
      },
    );
  }
}
