import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mew_app/app.dart';
import 'package:mew_app/data/game_state.dart';

void main() {
  testWidgets('first launch opens the MEW welcome screen', (tester) async {
    final directory = await Directory.systemTemp.createTemp('mew_widget_test_');
    Hive.init(directory.path);
    final box = await Hive.openBox<dynamic>('widget_game');
    final game = GameNotifier(box);
    await game.load();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [gameProvider.overrideWith((ref) => game)],
        child: const MewApp(),
      ),
    );

    expect(find.text('MEW'), findsOneWidget);
    expect(find.text('Your Little World of Virtual Friends'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await box.deleteFromDisk();
    await Hive.close();
    await directory.delete(recursive: true);
  });
}
