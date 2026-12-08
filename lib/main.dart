import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'screens/main_menu_screen.dart';
import 'services/audio_service.dart';
import 'services/save_service.dart';
import 'utils/game_constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Force Landscape Orientation for mobile gameplay.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  await SaveService.instance.init();
  AudioService.instance.updateSettings(SaveService.instance.audioSettings);

  runApp(const PantryRescueApp());
}

class PantryRescueApp extends StatelessWidget {
  const PantryRescueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: GameConstants.appTitleEn,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: GameColors.greenPrimary,
          primary: GameColors.greenPrimary,
          secondary: GameColors.orangePrimary,
          surface: GameColors.creamBackground,
        ),
        scaffoldBackgroundColor: GameColors.creamBackground,
      ),
      home: const MainMenuScreen(),
    );
  }
}
