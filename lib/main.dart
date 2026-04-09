import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'ui/studio/studio_activity.dart';
import 'core/scene/scene_manager.dart';
import 'audio/mixer/audio_mixer.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OBSMobileApp());
}

class OBSMobileApp extends StatelessWidget {
  const OBSMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SceneManager()),
        ChangeNotifierProvider(create: (_) => AudioMixer()),
      ],
      child: MaterialApp(
        title: 'OBS Mobile',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: const Color(0xFF1A1A1A),
          primaryColor: Colors.orange,
          colorScheme: const ColorScheme.dark(
            primary: Colors.orange,
            secondary: Colors.orangeAccent,
            surface: Color(0xFF2D2D2D),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF2D2D2D),
            elevation: 0,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
          ),
          sliderTheme: SliderThemeData(
            activeTrackColor: Colors.orange,
            thumbColor: Colors.orange,
            inactiveTrackColor: Colors.white24,
            overlayColor: Colors.orange.withOpacity(0.24),
          ),
        ),
        home: const StudioActivity(),
      ),
    );
  }
}