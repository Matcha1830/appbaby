import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class CameraViewModel extends ChangeNotifier {
  // ------------------- CONFIG -------------------
  static const String broker = '10.147.214.164';
  static const int port = 1883;
  static const String commandTopic = 'baby/camera/command';
  static const String clientId = 'flutter_babycam';
  static const String rtspUrl = 'rtsp://10.147.214.164:8554/babycam';

  // ------------------- STATE -------------------
  bool _isConnected = false;
  bool _isStreaming = false;
  String? _error;

  bool get isConnected => _isConnected;
  bool get isStreaming => _isStreaming;
  String? get error => _error;

  // ------------------- MQTT -------------------
  MqttServerClient? _client;

  // ------------------- RTSP -------------------
  late final Player _player;
  late final VideoController _videoController; // Ganti nama
  bool _playerReady = false;

  // PUBLISH GETTER
  VideoController get videoController => _videoController;
  bool get playerReady => _playerReady; // PUBLISH

  CameraViewModel() {
    _player = Player();
    _videoController = VideoController(_player);
    _connectMqtt();
  }

  // ---------- MQTT ----------
  Future<void> _connectMqtt() async {
    _client = MqttServerClient.withPort(broker, clientId, port)
      ..logging(on: false)
      ..keepAlivePeriod = 20
      ..autoReconnect = true;

    final connMsg = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .startClean()
        .withWillQos(MqttQos.atLeastOnce);
    _client!.connectionMessage = connMsg;

    try {
      debugPrint('MQTT: Menghubungkan...');
      await _client!.connect();
      _isConnected = true;
      notifyListeners();
      _subscribe();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void _subscribe() {
    _client!.subscribe(commandTopic, MqttQos.atLeastOnce);
    _client!.updates!.listen((List<MqttReceivedMessage<MqttMessage?>>? c) {
      final msg = c![0].payload as MqttPublishMessage;
      final payload = MqttPublishPayload.bytesToStringAsString(msg.payload.message);
      debugPrint('MQTT ← $payload');
    });
  }

  void _send(String action) {
    if (!_isConnected) return;
    final json = jsonEncode({'action': action});
    final builder = MqttClientPayloadBuilder()..addString(json);
    _client!.publishMessage(commandTopic, MqttQos.atLeastOnce, builder.payload!);
    debugPrint('MQTT → $json');
  }

  // ---------- RTSP ----------
  Future<void> _startRtsp() async {
    await Future.delayed(const Duration(seconds: 1));
    await _player.open(Media(rtspUrl), play: true);
    _playerReady = true;
    notifyListeners();
  }

  Future<void> _stopRtsp() async {
    await _player.stop();
    _playerReady = false;
    notifyListeners();
  }

  // ---------- PUBLIC API ----------
  Future<void> toggleCamera(bool turnOn) async {
    if (turnOn == _isStreaming) return;

    if (turnOn) {
      _send('start');
      await _startRtsp();
    } else {
      _send('stop');
      await _stopRtsp();
    }

    _isStreaming = turnOn;
    notifyListeners();
  }

  @override
  void dispose() {
    _client?.disconnect();
    _player.dispose();
    super.dispose();
  }
}