import 'package:appbaby/firebase_options.dart';
import 'package:appbaby/notification_service.dart';
import 'package:appbaby/providers/camera_provider.dart';
import 'package:appbaby/providers/music_provider.dart';
import 'package:appbaby/screen/start_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:provider/provider.dart';

Future<void> handleBackgroundMessage(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Background: ${message.notification?.title}");
}

Future<void> main() async {
  MediaKit.ensureInitialized();
  PlayerConfiguration(
    vo: 'gpu',
    ready: null,
    protocolWhitelist: ['rtsp', 'tcp'],
  );
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  try {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      await FirebaseAuth.instance.signInAnonymously();
      print("Login anonim berhasil: ${FirebaseAuth.instance.currentUser?.uid}");
    } else {
      print("Sudah login: ${user.uid}");
    }
  } catch (e) {
    print("Error login anonim: $e");
  }
  final notificationService = NotificationService();
  await notificationService.initFCM();

  FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CameraViewModel()),
        ChangeNotifierProvider(create: (_) => MusicProvider()),
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Baby Monitor',
        home: Startpage(),
      ),
    );
  }
}

Future<void> hendleBackgroundMessage(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print("Massage: ${message.notification?.title}");
}
