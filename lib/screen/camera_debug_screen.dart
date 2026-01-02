// import 'package:flutter/material.dart';
// import 'package:flutter_vlc_player/flutter_vlc_player.dart';
// import 'package:mqtt_client/mqtt_client.dart';
// import 'package:mqtt_client/mqtt_server_client.dart';
// import 'dart:convert';
// import 'dart:async';

// class DebugCameraPage extends StatefulWidget {
//   const DebugCameraPage({super.key});

//   @override
//   State<DebugCameraPage> createState() => _DebugCameraPageState();
// }

// class _DebugCameraPageState extends State<DebugCameraPage> {
//   // State sederhana
//   bool isCameraOn = false;
//   bool isMqttConnected = false;

//   // MQTT Client
//   final MqttServerClient mqttClient = MqttServerClient('192.168.100.59', '');
//   static const String mqttTopic = "baby/camera/command";

//   // VLC Controller
//   VlcPlayerController? _vlcController;
//   bool _isInitialized = false;
//   bool _isPlaying = false;

//   @override
//   void initState() {
//     super.initState();
//     _setupMqtt();
//     _initVlc();
//   }

//   void _setupMqtt() async {
//     mqttClient.port = 1883;
//     mqttClient.logging(on: false);
//     mqttClient.keepAlivePeriod = 30;
//     mqttClient.onConnected = _onMqttConnected;
//     mqttClient.onDisconnected = _onMqttDisconnected;
//     mqttClient.clientIdentifier = 'debug_camera_${DateTime.now().millisecondsSinceEpoch}';

//     try {
//       await mqttClient.connect();
//     } catch (e) {
//       print('MQTT Connect Error: $e');
//     }
//   }

//   void _onMqttConnected() {
//     setState(() {
//       isMqttConnected = true;
//     });
//     print('MQTT Connected');
//     mqttClient.subscribe(mqttTopic, MqttQos.atLeastOnce);
//   }

//   void _onMqttDisconnected() {
//     setState(() {
//       isMqttConnected = false;
//     });
//     print('MQTT Disconnected');
//   }

//   void _publishCommand(String action) {
//     if (mqttClient.connectionStatus?.state != MqttConnectionState.connected) {
//       print('MQTT Not Connected - Cannot Publish');
//       return;
//     }

//     final builder = MqttClientPayloadBuilder();
//     final Map<String, dynamic> command = {'action': action, 'device': 'camera'};
//     builder.addString(json.encode(command));

//     mqttClient.publishMessage(mqttTopic, MqttQos.atLeastOnce, builder.payload!);
//     print('Published: $action');
//   }

//   void _initVlc() {
//     if (_isInitialized) return;

//     print('Initializing VLC...');
//     _vlcController = VlcPlayerController.network(
//       'rtsp://192.168.100.59:8554/babycam',
//       autoPlay: false,
//       options: VlcPlayerOptions(
//         extras: [
//           '--rtsp-tcp',
//           '--network-caching=3000',
//           '--live-caching=3000',
//           '--rtsp-timeout=10000',
//           '--avcodec-hw=none',
//           '--no-omx',
//           '--verbose=2',
//         ],
//       ),
//     );

//     _vlcController!.addListener(() {
//       final controller = _vlcController!;
//       print('VLC State: Playing=${controller.value.isPlaying}, '
//             'Buffer=${controller.value.bufferPercent}%, '
//             'Position=${controller.value.position.inSeconds}s');

//       if (controller.value.hasError) {
//         print('VLC Error: ${controller.value.errorDescription}');
//       }

//       setState(() {
//         _isPlaying = controller.value.isPlaying;
//       });
//     });

//     _isInitialized = true;
//   }

//   void _toggleCamera(bool value) {
//     setState(() {
//       isCameraOn = value;
//     });

//     if (value) {
//       if (!isMqttConnected) {
//         print('MQTT Not Ready - Retrying in 1s...');
//         Timer(const Duration(seconds: 1), () => _toggleCamera(true));
//         return;
//       }
//       _publishCommand('start');
//       // Delay 2s sebelum play
//       Timer(const Duration(seconds: 2), () {
//         if (_vlcController != null && mounted) {
//           _vlcController!.play();
//           print('VLC Play Triggered');
//         }
//       });
//     } else {
//       _publishCommand('stop');
//       if (_vlcController != null) {
//         _vlcController!.pause();
//         print('VLC Paused');
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _publishCommand('stop');
//     _vlcController?.pause();
//     _vlcController?.removeListener(() {});
//     _vlcController?.dispose();
//     mqttClient.disconnect();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // Status Text
//             Text(
//               'MQTT: ${isMqttConnected ? "Connected" : "Disconnected"}',
//               style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 20),

//             // Toggle Button
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Text('Camera: ', style: TextStyle(fontSize: 18)),
//                 Switch(
//                   value: isCameraOn,
//                   onChanged: _toggleCamera,
//                   activeThumbColor: Colors.green,
//                 ),
//                 Text(isCameraOn ? 'ON' : 'OFF', style: const TextStyle(fontSize: 18)),
//               ],
//             ),
//             const SizedBox(height: 20),

//             // Video Container (Fixed Size for Debug)
//             Container(
//               height: 240,  // Slightly larger for debug
//               width: double.infinity,
//               decoration: BoxDecoration(
//                 color: Colors.black,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.grey, width: 2),
//               ),
//               child: _vlcController == null
//                   ? const Center(
//                       child: CircularProgressIndicator(color: Colors.white),
//                     )
//                   : Stack(
//                       children: [
//                         VlcPlayer(
//                           controller: _vlcController!,
//                           aspectRatio: 16 / 9,
//                           placeholder: Container(
//                             color: Colors.black,
//                             child: const Center(
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   CircularProgressIndicator(color: Colors.white),
//                                   SizedBox(height: 10),
//                                   Text('Waiting for Stream...', style: TextStyle(color: Colors.white)),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ),
//                         // Simple Overlay if Not Playing
//                         if (!_isPlaying && isCameraOn)
//                           Container(
//                             color: Colors.black54,
//                             child: const Center(
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   CircularProgressIndicator(color: Colors.white),
//                                   SizedBox(height: 10),
//                                   Text('Buffering...', style: TextStyle(color: Colors.white)),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         if (!isCameraOn)
//                           const Center(
//                             child: Icon(Icons.videocam_off, size: 64, color: Colors.grey),
//                           ),
//                       ],
//                     ),
//             ),
//             const SizedBox(height: 20),

//             // Debug Info
//             const Expanded(
//               child: SingleChildScrollView(
//                 child: Text(
//                   'Debug Log: Check console for VLC/MQTT details. '
//                   'Toggle ON: Expect MQTT publish, delay 2s, then play. '
//                   'Look for "Buffer >20%" in logs.',
//                   style: TextStyle(fontSize: 14, color: Colors.grey),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }