import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'hud_overlay.dart';
import 'rider_game.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const NeonRiderApp());
}

class NeonRiderApp extends StatelessWidget {
  const NeonRiderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Neon Rider',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF050508),
      ),
      home: Scaffold(
        backgroundColor: const Color(0xFF050508),
        body: GameWidget<RiderGame>(
          game: RiderGame(),
          backgroundBuilder: (_) => Container(
            color: const Color(0xFF050508),
          ),
          overlayBuilderMap: {
            RiderGame.menuOverlayId: (context, game) => MenuOverlay(game: game),
            RiderGame.garageOverlayId: (context, game) =>
                GarageOverlay(game: game),
            RiderGame.hudOverlayId: (context, game) => HudOverlay(game: game),
            RiderGame.pauseOverlayId: (context, game) =>
                PauseOverlay(game: game),
            RiderGame.gameOverOverlayId: (context, game) =>
                GameOverOverlay(game: game),
          },
          initialActiveOverlays: const [RiderGame.menuOverlayId],
        ),
      ),
    );
  }
}
