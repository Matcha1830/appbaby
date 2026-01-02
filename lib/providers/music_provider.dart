import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MusicProvider extends ChangeNotifier {
  // MQTT
  final MqttServerClient client = MqttServerClient('10.147.214.164', '');
  static const String commandTopic = "baby/lullaby/command";
  static const String statusTopic = "baby/lullaby/status"; // Topic baru untuk status dari Pi
  bool isMqttConnected = false;

  // HTTP
  static const String apiUrl = 'http://10.147.214.164:8080';

  // State
  List<String> musicList = [];
  String? currentPlaying;
  bool isPlaying = false;
  bool isLoading = true;
  String fetchError = '';

  // Volume
  int volume = 50;
  static const int minVolume = 0;
  static const int maxVolume = 100;

  // State tambahan untuk toggle dari home
  bool isMusicOn = false;

  MusicProvider() {
    _setupMqttClient();
    fetchMusicList();
  }

  void _setupMqttClient() async {
    client.port = 1883;
    client.logging(on: false);
    client.keepAlivePeriod = 30;
    client.onConnected = _onConnected;
    client.onDisconnected = _onDisconnected;
    client.clientIdentifier = 'flutter_music_control';

    try {
      await client.connect();
    } catch (e) {
      print('DEBUG MQTT: Gagal terhubung ke MQTT Broker: $e');
      client.disconnect();
    }
  }

  void _onConnected() {
    isMqttConnected = true;
    print('DEBUG MQTT: Terhubung!');
    
    // Subscribe ke topic command (untuk publish) dan status (untuk receive)
    client.subscribe(commandTopic, MqttQos.atLeastOnce);
    client.subscribe(statusTopic, MqttQos.atLeastOnce);
    
    // Listener untuk semua topic
    client.updates!.listen((List<MqttReceivedMessage<MqttMessage?>>? c) {
      final msg = c![0];
      final topic = msg.topic;
      final payloadStr = MqttPublishPayload.bytesToStringAsString(
          (msg.payload as MqttPublishMessage).payload.message);
      
      print('DEBUG MQTT: Received on $topic: $payloadStr');
      
      // Handle status dari Pi (sinkronisasi)
      if (topic == statusTopic) {
        try {
          final payload = jsonDecode(payloadStr);
          final status = payload['status'];
          final song = payload['song'];
          
          if (status == 'playing') {
            isPlaying = true;
            currentPlaying = song;
            isMusicOn = true;
            print('Status dari Pi: Sedang memutar $song');
          } else if (status == 'stopped') {
            isPlaying = false;
            currentPlaying = null;
            isMusicOn = false;
            print('Status dari Pi: Musik dihentikan');
          }
          
          notifyListeners(); // Update UI otomatis (ikon pause/play berubah)
        } catch (e) {
          print('Error parsing status: $e');
        }
      }
    });
    
    notifyListeners();
  }

  void _onDisconnected() {
    isMqttConnected = false;
    print('DEBUG MQTT: Terputus!');
    notifyListeners();
  }

  void _publishCommand(String action, {String? filename}) {
    if (client.connectionStatus!.state != MqttConnectionState.connected) {
      print('DEBUG MQTT: GAGAL PUBLISH: MQTT client tidak terhubung.');
      _setupMqttClient();
      return;
    }

    final builder = MqttClientPayloadBuilder();
    final Map<String, dynamic> command = {'action': action};

    if (action == 'play' && filename != null) {
      command['song'] = filename;
    } else if (action == 'volume' && filename != null) {
      command['volume'] = int.tryParse(filename) ?? volume;
    }

    builder.addString(json.encode(command));

    client.publishMessage(commandTopic, MqttQos.atLeastOnce, builder.payload!);
    print('DEBUG MQTT: PUBLISH $action untuk $filename');
  }

  Future<void> fetchMusicList() async {
    final url = Uri.parse('$apiUrl/music');

    isLoading = true;
    fetchError = '';
    notifyListeners();

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        musicList = data.cast<String>();
        isLoading = false;
        print('DEBUG HTTP: Daftar lagu berhasil dimuat. Total: ${musicList.length}');
      } else {
        fetchError = 'Gagal memuat daftar lagu (Status: ${response.statusCode})';
        isLoading = false;
        print('DEBUG HTTP: Error status code: ${response.statusCode}');
        print('DEBUG HTTP: Response body: ${response.body}');
      }
    } catch (e) {
      fetchError = 'Gagal terhubung ke server RPi ($e)';
      isLoading = false;
      print('DEBUG HTTP: Error fetching music list: $e');
    }
    notifyListeners();
  }

  Future<void> playMusic(String filename) async {
    if (isMqttConnected) {
      _publishCommand('play', filename: filename);
      currentPlaying = filename;
      isPlaying = true;
      isMusicOn = true;
    } else {
      print('GAGAL PLAY: MQTT tidak terhubung.');
    }
    notifyListeners();
  }

  Future<void> stopMusic() async {
    if (isMqttConnected) {
      _publishCommand('stop');
      currentPlaying = null;
      isPlaying = false;
      isMusicOn = false;
    } else {
      print('GAGAL STOP: MQTT tidak terhubung.');
    }
    notifyListeners();
  }

  Future<void> setVolume(int newVolume) async {
    if (newVolume < minVolume || newVolume > maxVolume) return;

    volume = newVolume;
    _publishCommand('volume', filename: newVolume.toString());
    notifyListeners();
  }

  void toggleMusic(bool val) {
    isMusicOn = val;
    if (val) {
      if (currentPlaying != null) {
        playMusic(currentPlaying!);
      } else if (musicList.isNotEmpty) {
        playMusic(musicList.first);
      }
    } else {
      stopMusic();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    client.updates?.listen(null);
    client.onConnected = null;
    client.onDisconnected = null;
    client.disconnect();
    super.dispose();
    print('MusicProvider: Disposed');
  }
}