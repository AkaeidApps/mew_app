import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/game_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final game = await createGame();
  runApp(
    ProviderScope(
      overrides: [gameProvider.overrideWith((ref) => game)],
      child: const MewApp(),
    ),
  );
}
