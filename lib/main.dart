import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

import 'audio_handler.dart';
import 'retro_player_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final audioSession = await AudioSession.instance;
  await audioSession.configure(const AudioSessionConfiguration.music());

  final audioHandler = await initAudioServiceHandler();

  runApp(ProviderScope(
    overrides: [
      audioHandlerProvider.overrideWithValue(audioHandler),
      audioPlayerProvider.overrideWithValue(AudioPlayer()),
    ],
    child: const MyApp(),
  ));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.black,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF00FFFF),
        secondary: Color(0xFFFF00FF),
        surface: Colors.black,
      ),
      textTheme: GoogleFonts.pressStart2pTextTheme(
        ThemeData.dark().textTheme,
      ).apply(
        bodyColor: const Color(0xFF00FFFF),
        displayColor: const Color(0xFFFF00FF),
      ),
      useMaterial3: true,
    );

    return MaterialApp(
      title: 'ReTROPlay',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: const RetroPlayerScreen(),
    );
  }
}
