import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/home_shell.dart';
import 'screens/splash_preload_screen.dart';
import 'services/audio_player_service.dart';
import 'services/library_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const WatarSakeenaApp());
}

class WatarSakeenaApp extends StatefulWidget {
  const WatarSakeenaApp({super.key});

  @override
  State<WatarSakeenaApp> createState() => _WatarSakeenaAppState();
}

class _WatarSakeenaAppState extends State<WatarSakeenaApp> {
  final LibraryService _library = LibraryService();
  final AudioPlayerService _player = AudioPlayerService();

  @override
  void initState() {
    super.initState();
    _library.init();
  }

  @override
  void dispose() {
    _player.dispose();
    _library.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'وتر وسكينة',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme(),
      home: AnimatedBuilder(
        animation: _library,
        builder: (context, _) {
          if (_library.isPreloading) {
            return SplashPreloadScreen(library: _library);
          }
          return HomeShell(library: _library, player: _player);
        },
      ),
    );
  }
}
