import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:googleapis/fcm/v1.dart' as fcm;
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

class NotificationService {
  // ==================== KONFIGURASI ====================
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final _firebaseMessaging = FirebaseMessaging.instance;
  final _firestore = FirebaseFirestore.instance;

  // Path ke file Service Account JSON (copy dari Raspberry Pi)
  static const String _serviceAccountPath = 'assets/appbaby-d163b-5f7ca63e725c.json';

  // Project ID dari firebase_options.dart
  static const String projectId = 'appbaby-d163b';

  // Channel Android
  static const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'baby_monitoring_channel',
    'Baby Monitoring',
    description: 'Notifikasi tangisan bayi',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  // Token FCM perangkat
  String? _currentFcmToken;

  // ID dokumen terakhir yang sudah diproses
  String? _lastProcessedDocId;

  // ==================== INIT ====================
  Future<void> initFCM() async {
    // 1. Request permission
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // 2. Inisialisasi local notifications
    await _initLocalNotifications();

    // 3. Dapatkan FCM Token
    _currentFcmToken = await _firebaseMessaging.getToken();
    print("FCM Token: $_currentFcmToken");

    // 4. Simpan token ke Firestore (opsional)
    if (_currentFcmToken != null) {
      await _saveTokenToFirestore(_currentFcmToken!);
    }

    // 5. Dengarkan perubahan Firestore
    _listenToCryRecords();

    // 6. Handle foreground message
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
  }

  // ==================== SIMPAN TOKEN ====================
  Future<void> _saveTokenToFirestore(String token) async {
    await _firestore.collection('devices').doc('phone_1').set({
      'fcm_token': token,
      'device_name': 'Parent Phone',
      'last_active': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ==================== LOCAL NOTIFICATIONS ====================
  Future<void> _initLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        print('Notifikasi diklik: ${response.payload}');
      },
    );

    // Buat channel
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(channel);
  }

  // ==================== FIRESTORE LISTENER ====================
  void _listenToCryRecords() {
    _firestore
        .collection('cry_records')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((QuerySnapshot snapshot) async {
      if (snapshot.docs.isEmpty) return;

      final doc = snapshot.docs.first;
      final data = doc.data() as Map<String, dynamic>;

      // Cek apakah dokumen baru
      if (_isNewRecord(doc.id)) {
        print("Tangisan baru terdeteksi! Confidence: ${data['confidence']}");
        await _sendFcmToSelf(data);
      }
    }, onError: (error) {
      print("Error Firestore listener: $error");
    });
  }

  bool _isNewRecord(String docId) {
    if (_lastProcessedDocId == null || _lastProcessedDocId != docId) {
      _lastProcessedDocId = docId;
      return true;
    }
    return false;
  }

  // ==================== FCM V1: KIRIM KE DIRI SENDIRI ====================
  Future<String?> _getAccessToken() async {
    try {
      final jsonString = await rootBundle.loadString(_serviceAccountPath);
      final serviceAccount = json.decode(jsonString) as Map<String, dynamic>;

      final credentials = ServiceAccountCredentials.fromJson(serviceAccount);
      // Use the cloud platform OAuth scope string directly (avoid referencing undefined symbol)
      final scopes = ['https://www.googleapis.com/auth/cloud-platform'];

      final client = await clientViaServiceAccount(credentials, scopes);
      final accessToken = client.credentials.accessToken;

      return accessToken.data;
    } catch (e) {
      print('Error generate access token: $e');
      return null;
    }
  }

  Future<void> _sendFcmToSelf(Map<String, dynamic> cryData) async {
    if (_currentFcmToken == null) return;

    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      print("Gagal generate access token FCM V1");
      return;
    }

    final confidence = (cryData['confidence'] as num?)?.toDouble() ?? 0.0;
    final timestamp = cryData['timestamp'] != null
        ? (cryData['timestamp'] as Timestamp).toDate().toString()
        : 'Sekarang';

    final message = fcm.Message()
      ..token = _currentFcmToken
      ..notification = (fcm.Notification()
        ..title = 'Bayi Menangis!'
        ..body = 'Keyakinan: ${(confidence * 100).toStringAsFixed(1)}%')
      ..data = {
        'type': 'cry_detected',
        'confidence': confidence.toString(),
        'timestamp': timestamp,
        'recordId': cryData['recordId'] ?? '',
      }
      ..android = (fcm.AndroidConfig()
        ..priority = 'high'
        ..notification = (fcm.AndroidNotification()
          ..sound = 'default'
          ..channelId = 'baby_monitoring_channel'));

    final url = Uri.parse('https://fcm.googleapis.com/v1/projects/$projectId/messages:send');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'message': message.toJson()}),
      );

      if (response.statusCode == 200) {
        print('FCM V1 berhasil dikirim!');
      } else {
        print('Gagal FCM V1: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error kirim FCM V1: $e');
    }
  }

  // ==================== HANDLE FOREGROUND MESSAGE ====================
  void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification != null) {
      _showLocalNotification(notification, message.data);
    }
  }

  Future<void> _showLocalNotification(
    RemoteNotification notification,
    Map<String, dynamic> data,
  ) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'baby_monitoring_channel',
      'Baby Monitoring',
      channelDescription: 'Notifikasi tangisan bayi',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
    );

    const NotificationDetails details = NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      notification.title,
      notification.body,
      details,
      payload: jsonEncode(data),
    );
  }
}