import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/audio/joules_audio_handler.dart';
import 'presentation/providers/player_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  JoulesAudioHandler handler;
  try {
    handler = await AudioService.init<JoulesAudioHandler>(
      builder: () => JoulesAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.example.hello_flutter.audio',
        androidNotificationChannelName: 'Joules',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
        androidNotificationIcon: 'mipmap/ic_launcher',
      ),
    );
  } catch (e, st) {
    debugPrint('AudioService init failed: $e\n$st');
    handler = JoulesAudioHandler();
  }

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(ProviderScope(
    overrides: [
      audioHandlerProvider.overrideWithValue(handler),
    ],
    child: const SoundWaveApp(),
  ));
}
