import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mew_app/data/game_state.dart';

void main() {
  late Directory directory;
  late Box<dynamic> box;
  late GameNotifier game;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('mew_test_');
    Hive.init(directory.path);
  });

  setUp(() async {
    box = await Hive.openBox<dynamic>(
      'test_${DateTime.now().microsecondsSinceEpoch}',
    );
    game = GameNotifier(box);
    await game.load();
  });

  tearDown(() async {
    await box.deleteFromDisk();
  });

  tearDownAll(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('first adoption is saved locally with starter supplies', () async {
    await game.finishAdoption(petCatalog.first, 'Mochi', 'Ari');

    expect(game.onboarded, isTrue);
    expect(game.nickname, 'Ari');
    expect(game.activePet?['name'], 'Mochi');
    expect(game.inventory['food'], 5);
    expect(box.get('save'), isA<String>());
  });

  test('feeding uses one snack and improves the pet', () async {
    await game.finishAdoption(petCatalog.first, 'Mochi', '');
    final before = game.activePet!['hunger'] as int;

    await game.act('Feed');

    expect(game.inventory['food'], 4);
    expect(game.activePet!['hunger'], lessThan(before));
    expect(game.feedCount, 1);
  });

  test('a reward cannot be collected twice on the same local day', () async {
    await game.claimReward();
    final balance = game.coins;
    await game.claimReward();

    expect(game.coins, balance);
    expect(game.lastRewardDate, isNotEmpty);
  });

  test('backup import restores the local world', () async {
    await game.finishAdoption(petCatalog[1], 'Milo', 'Sam');
    game.coins = 777;
    final backup = await game.exportData();
    await game.reset();

    expect(await game.importData(backup), isTrue);
    expect(game.coins, 777);
    expect(game.activePet?['name'], 'Milo');
    expect(await game.importData('{broken'), isFalse);
  });
}
