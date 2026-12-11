import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

const petCatalog = <PetKind>[
  PetKind('Luna', 'Cat', '🐱', 0xFFFFD6E7, 100),
  PetKind('Milo', 'Dog', '🐶', 0xFFFFE4B8, 120),
  PetKind('Mimi', 'Rabbit', '🐰', 0xFFE7DEFF, 140),
  PetKind('Coco', 'Bird', '🐥', 0xFFD5F5E9, 160),
  PetKind('Pip', 'Fox', '🦊', 0xFFFFDFCB, 260),
  PetKind('Boba', 'Bear', '🐻', 0xFFFFE4D6, 320),
  PetKind('Sprout', 'Dragon', '🐲', 0xFFD9F3CF, 450),
  PetKind('Pudding', 'Unicorn', '🦄', 0xFFF1DDFE, 650),
];

class PetKind {
  const PetKind(this.name, this.species, this.emoji, this.tint, this.price);
  final String name;
  final String species;
  final String emoji;
  final int tint;
  final int price;
}

class GameNotifier extends ChangeNotifier {
  GameNotifier(this._box);

  final Box<dynamic> _box;
  bool loaded = false;
  bool onboarded = false;
  bool introSeen = false;
  String nickname = 'Little Friend';
  String avatar = '😊';
  int coins = 160;
  int gems = 8;
  String activePetId = '';
  String lastRewardDate = '';
  int streak = 0;
  int tab = 0;
  String themeMode = 'system';
  bool sound = true;
  String message = '';
  final List<Map<String, dynamic>> pets = [];
  final Map<String, int> inventory = {
    'food': 5,
    'drink': 3,
    'toy': 1,
    'medicine': 1,
  };
  final Set<String> claimedMissions = {};
  final Set<String> claimedAchievements = {};
  final List<String> decorations = [];
  int feedCount = 0;
  int playCount = 0;
  int bathCount = 0;
  int villageVisits = 0;
  String missionDate = '';
  final Map<String, int> dailyCounts = {
    'feed': 0,
    'play': 0,
    'bath': 0,
    'village': 0,
  };

  Map<String, dynamic>? get activePet {
    for (final pet in pets) {
      if (pet['id'] == activePetId) return pet;
    }
    return pets.isEmpty ? null : pets.first;
  }

  Future<void> load() async {
    try {
      final raw = _box.get('save');
      if (raw is String) _restore(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      await reset();
    }
    final today = _dateKey(DateTime.now());
    if (missionDate != today) {
      missionDate = today;
      dailyCounts
        ..clear()
        ..addAll({'feed': 0, 'play': 0, 'bath': 0, 'village': 0});
      claimedMissions.clear();
    }
    _applyOfflineProgress();
    loaded = true;
    notifyListeners();
  }

  void _restore(Map<String, dynamic> data) {
    onboarded = data['onboarded'] == true;
    introSeen = data['introSeen'] == true;
    nickname = (data['nickname'] as String?) ?? nickname;
    avatar = (data['avatar'] as String?) ?? avatar;
    coins = (data['coins'] as num?)?.toInt() ?? coins;
    gems = (data['gems'] as num?)?.toInt() ?? gems;
    activePetId = (data['activePetId'] as String?) ?? '';
    lastRewardDate = (data['lastRewardDate'] as String?) ?? '';
    streak = (data['streak'] as num?)?.toInt() ?? 0;
    themeMode =
        (data['themeMode'] as String?) ??
        (data['darkMode'] == true ? 'dark' : 'light');
    sound = data['sound'] != false;
    pets
      ..clear()
      ..addAll(
        ((data['pets'] as List?) ?? []).whereType<Map>().map(
          (item) => Map<String, dynamic>.from(item),
        ),
      );
    inventory
      ..clear()
      ..addAll(
        Map<String, dynamic>.from(data['inventory'] as Map? ?? {})
            .map((key, value) => MapEntry(key, (value as num).toInt())),
      );
    claimedMissions
      ..clear()
      ..addAll(((data['claimedMissions'] as List?) ?? []).whereType<String>());
    claimedAchievements
      ..clear()
      ..addAll(
        ((data['claimedAchievements'] as List?) ?? []).whereType<String>(),
      );
    decorations
      ..clear()
      ..addAll(((data['decorations'] as List?) ?? []).whereType<String>());
    feedCount = (data['feedCount'] as num?)?.toInt() ?? 0;
    playCount = (data['playCount'] as num?)?.toInt() ?? 0;
    bathCount = (data['bathCount'] as num?)?.toInt() ?? 0;
    villageVisits = (data['villageVisits'] as num?)?.toInt() ?? 0;
    missionDate = (data['missionDate'] as String?) ?? '';
    dailyCounts
      ..clear()
      ..addAll(
        Map<String, dynamic>.from(data['dailyCounts'] as Map? ?? {})
            .map((key, value) => MapEntry(key, (value as num).toInt())),
      );
  }

  Map<String, dynamic> _snapshot() => {
    'onboarded': onboarded,
    'introSeen': introSeen,
    'nickname': nickname,
    'avatar': avatar,
    'coins': coins,
    'gems': gems,
    'activePetId': activePetId,
    'lastRewardDate': lastRewardDate,
    'streak': streak,
    'themeMode': themeMode,
    'sound': sound,
    'pets': pets,
    'inventory': inventory,
    'claimedMissions': claimedMissions.toList(),
    'claimedAchievements': claimedAchievements.toList(),
    'decorations': decorations,
    'feedCount': feedCount,
    'playCount': playCount,
    'bathCount': bathCount,
    'villageVisits': villageVisits,
    'missionDate': missionDate,
    'dailyCounts': dailyCounts,
  };

  Future<void> _save() async {
    await _box.put('save', jsonEncode(_snapshot()));
    await _box.put('updatedAt', DateTime.now().millisecondsSinceEpoch);
    notifyListeners();
  }

  void _applyOfflineProgress() {
    final raw = _box.get('updatedAt');
    if (raw is int && pets.isNotEmpty) {
      final elapsedHours = DateTime.now()
          .difference(DateTime.fromMillisecondsSinceEpoch(raw))
          .inHours;
      if (elapsedHours > 0) {
        for (final pet in pets) {
          pet['hunger'] = _clamp(
            (pet['hunger'] as num).toInt() + elapsedHours * 2,
          );
          pet['happiness'] = _clamp(
            (pet['happiness'] as num).toInt() - elapsedHours,
          );
          pet['energy'] = _clamp(
            (pet['energy'] as num).toInt() + elapsedHours * 3,
          );
          pet['cleanliness'] = _clamp(
            (pet['cleanliness'] as num).toInt() - elapsedHours,
          );
          if ((pet['hunger'] as int) > 88) {
            pet['health'] = _clamp((pet['health'] as int) - 1);
          }
          pet['ageDays'] = (pet['ageDays'] as int? ?? 0) + elapsedHours ~/ 24;
          pet['lastUpdated'] = DateTime.now().millisecondsSinceEpoch;
        }
      }
    }
  }

  Future<void> finishAdoption(
    PetKind kind,
    String petName,
    String playerName,
  ) async {
    onboarded = true;
    introSeen = true;
    nickname = playerName.trim().isEmpty ? 'Little Friend' : playerName.trim();
    final pet = _newPet(
      kind,
      petName.trim().isEmpty ? kind.name : petName.trim(),
    );
    pets.add(pet);
    activePetId = pet['id'] as String;
    _checkAchievements();
    await _save();
  }

  Future<void> finishIntro() async {
    introSeen = true;
    await _save();
  }

  Future<void> updateProfile({
    required String nickname,
    required String avatar,
  }) async {
    this.nickname = nickname.trim().isEmpty ? 'Little Friend' : nickname.trim();
    this.avatar = avatar;
    await _save();
  }

  Map<String, dynamic> _newPet(PetKind kind, String name) => {
    'id': '${DateTime.now().microsecondsSinceEpoch}',
    'name': name,
    'species': kind.species,
    'emoji': kind.emoji,
    'tint': kind.tint,
    'personality': _personalityFor(kind.species),
    'rarity': _rarityFor(kind.species),
    'ageDays': 0,
    'evolutionStage': 0,
    'animation': 'idle',
    'hunger': 18,
    'happiness': 86,
    'energy': 78,
    'health': 100,
    'cleanliness': 84,
    'xp': 0,
    'level': 1,
    'favorite': false,
    'createdAt': DateTime.now().millisecondsSinceEpoch,
    'lastUpdated': DateTime.now().millisecondsSinceEpoch,
  };

  String _personalityFor(String species) => switch (species) {
    'Cat' => 'Curious',
    'Dog' => 'Playful',
    'Rabbit' => 'Gentle',
    'Bird' => 'Cheerful',
    'Fox' => 'Mischievous',
    'Bear' => 'Cuddly',
    'Dragon' => 'Brave',
    _ => 'Dreamy',
  };

  String _rarityFor(String species) => switch (species) {
    'Fox' || 'Bear' => 'Rare',
    'Dragon' => 'Epic',
    'Unicorn' => 'Legendary',
    _ => 'Common',
  };

  Future<void> setTab(int value) async {
    tab = value;
    if (value == 2) {
      villageVisits++;
      dailyCounts['village'] = (dailyCounts['village'] ?? 0) + 1;
    }
    notifyListeners();
    await _save();
  }

  Future<void> setActive(String id) async {
    activePetId = id;
    await _save();
  }

  Future<void> renamePet(String id, String name) async {
    final pet = pets.firstWhere((item) => item['id'] == id);
    if (name.trim().isNotEmpty) pet['name'] = name.trim();
    await _save();
  }

  Future<void> toggleFavorite(String id) async {
    final pet = pets.firstWhere((item) => item['id'] == id);
    pet['favorite'] = !(pet['favorite'] as bool? ?? false);
    await _save();
  }

  int _clamp(int value) => value.clamp(0, 100);

  Future<void> act(String action) async {
    final pet = activePet;
    if (pet == null) return;
    final (item, stat, delta, xp, feedback) = switch (action) {
      'Feed' => (
        'food',
        'hunger',
        -24,
        5,
        'Yum! ${pet['name']} loved that snack!',
      ),
      'Drink' => ('drink', 'health', 4, 2, 'A refreshing sip!'),
      'Play' => (null, 'happiness', 20, 8, 'What a lovely playtime!'),
      'Sleep' => (null, 'energy', 32, 4, 'Sweet dreams, little one.'),
      'Bath' => (null, 'cleanliness', 30, 5, 'All fresh and fluffy!'),
      'Train' => (null, 'xp', 0, 14, 'Brilliant training!'),
      'Heal' => ('medicine', 'health', 34, 4, 'Feeling much better!'),
      _ => (null, 'happiness', 4, 1, 'A little cuddle goes a long way!'),
    };
    if (item != null && (inventory[item] ?? 0) < 1) {
      message =
          'You are out of ${item == 'food' ? 'snacks' : item}. Visit the shop!';
      notifyListeners();
      return;
    }
    if (item != null) inventory[item] = (inventory[item] ?? 0) - 1;
    if (action == 'Play') pet['energy'] = _clamp((pet['energy'] as int) - 12);
    if (action == 'Train') pet['energy'] = _clamp((pet['energy'] as int) - 10);
    if (action == 'Sleep') {
      pet['energy'] = _clamp((pet['energy'] as int) + delta);
    } else {
      pet[stat] = _clamp((pet[stat] as int) + delta);
    }
    pet['xp'] = (pet['xp'] as int) + xp;
    if (action == 'Feed') {
      feedCount++;
      dailyCounts['feed'] = (dailyCounts['feed'] ?? 0) + 1;
    }
    if (action == 'Play') {
      playCount++;
      dailyCounts['play'] = (dailyCounts['play'] ?? 0) + 1;
    }
    if (action == 'Bath') {
      bathCount++;
      dailyCounts['bath'] = (dailyCounts['bath'] ?? 0) + 1;
    }
    pet['animation'] = action.toLowerCase();
    pet['lastUpdated'] = DateTime.now().millisecondsSinceEpoch;
    _levelCheck(pet);
    message = feedback;
    _checkAchievements();
    await _save();
  }

  void _levelCheck(Map<String, dynamic> pet) {
    var xp = pet['xp'] as int;
    var level = pet['level'] as int;
    while (xp >= level * 35) {
      xp -= level * 35;
      level++;
      coins += 35;
      pet['evolutionStage'] = level >= 10
          ? 2
          : level >= 5
          ? 1
          : 0;
      message = 'Level up! ${pet['name']} is now level $level! +35 coins';
    }
    pet['xp'] = xp;
    pet['level'] = level;
  }

  Future<void> buy(
    String id,
    int price,
    String currency, {
    String? item,
  }) async {
    if (id.startsWith('decor_') && decorations.contains(id)) {
      message = 'That decoration is already in your village.';
      notifyListeners();
      return;
    }
    if (currency == 'gems' ? gems < price : coins < price) {
      message =
          'You need more ${currency == 'gems' ? 'gems' : 'coins'} for that!';
      notifyListeners();
      return;
    }
    if (currency == 'gems') {
      gems -= price;
    } else {
      coins -= price;
    }
    if (item != null) inventory[item] = (inventory[item] ?? 0) + 1;
    if (id.startsWith('decor_')) decorations.add(id);
    if (id.startsWith('pet_')) {
      final kind = petCatalog.firstWhere(
        (kind) => kind.species == id.substring(4),
      );
      if (!pets.any((pet) => pet['species'] == kind.species)) {
        pets.add(_newPet(kind, kind.name));
      } else {
        coins += price;
        message = 'You already have this friend! Coins returned.';
        await _save();
        return;
      }
    }
    message = 'Added to your cozy little world!';
    _checkAchievements();
    await _save();
  }

  Future<void> claimReward() async {
    final today = _dateKey(DateTime.now());
    if (lastRewardDate == today) {
      message = 'You already collected today’s gift. Come back tomorrow!';
      notifyListeners();
      return;
    }
    final yesterday = _dateKey(
      DateTime.now().subtract(const Duration(days: 1)),
    );
    streak = lastRewardDate == yesterday ? streak + 1 : 1;
    lastRewardDate = today;
    final reward = 70 + ((streak - 1) % 7) * 10;
    coins += reward;
    inventory['food'] = (inventory['food'] ?? 0) + 1;
    message = 'Daily gift collected: $reward coins and a snack!';
    await _save();
  }

  String _dateKey(DateTime date) => '${date.year}-${date.month}-${date.day}';

  bool missionReady(String id) => switch (id) {
    'feed' => (dailyCounts['feed'] ?? 0) > 0,
    'play' => (dailyCounts['play'] ?? 0) > 0,
    'bath' => (dailyCounts['bath'] ?? 0) > 0,
    'village' => (dailyCounts['village'] ?? 0) > 0,
    _ => false,
  };

  Future<void> claimMission(String id) async {
    if (claimedMissions.contains(id) || !missionReady(id)) return;
    claimedMissions.add(id);
    coins += 25;
    message = 'Mission complete! +25 coins';
    await _save();
  }

  Future<void> setThemeMode(String value) async {
    themeMode = value;
    await _save();
  }

  Future<void> toggleSound() async {
    sound = !sound;
    await _save();
  }

  Future<String> exportData() async => jsonEncode(_snapshot());

  Future<bool> importData(String raw) async {
    final previous = Map<String, dynamic>.from(
      jsonDecode(jsonEncode(_snapshot())) as Map,
    );
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return false;
      if (decoded['pets'] is! List || decoded['inventory'] is! Map) {
        return false;
      }
      if (decoded['coins'] is! num ||
          (decoded['coins'] as num) < 0 ||
          decoded['gems'] is! num ||
          (decoded['gems'] as num) < 0) {
        return false;
      }
      const statKeys = [
        'hunger',
        'happiness',
        'energy',
        'health',
        'cleanliness',
        'xp',
        'level',
        'tint',
      ];
      for (final rawPet in decoded['pets'] as List) {
        if (rawPet is! Map) return false;
        final pet = Map<String, dynamic>.from(rawPet);
        if (pet['id'] is! String ||
            pet['name'] is! String ||
            pet['species'] is! String ||
            pet['emoji'] is! String ||
            statKeys.any((key) => pet[key] is! num)) {
          return false;
        }
        if (statKeys
            .take(5)
            .any((key) => (pet[key] as num) < 0 || (pet[key] as num) > 100)) {
          return false;
        }
      }
      final importedInventory = Map<String, dynamic>.from(
        decoded['inventory'] as Map,
      );
      if (importedInventory.values.any((value) => value is! num || value < 0)) {
        return false;
      }
      _restore(decoded);
      await _save();
      return true;
    } catch (_) {
      _restore(previous);
      return false;
    }
  }

  Future<void> reset() async {
    await _box.clear();
    onboarded = false;
    introSeen = false;
    nickname = 'Little Friend';
    avatar = '😊';
    themeMode = 'system';
    coins = 160;
    gems = 8;
    activePetId = '';
    lastRewardDate = '';
    streak = 0;
    sound = true;
    pets.clear();
    inventory
      ..clear()
      ..addAll({'food': 5, 'drink': 3, 'toy': 1, 'medicine': 1});
    claimedMissions.clear();
    claimedAchievements.clear();
    decorations.clear();
    feedCount = playCount = bathCount = villageVisits = 0;
    missionDate = _dateKey(DateTime.now());
    dailyCounts
      ..clear()
      ..addAll({'feed': 0, 'play': 0, 'bath': 0, 'village': 0});
    tab = 0;
    message = 'Your new little world is ready!';
    await _save();
  }

  void _checkAchievements() {
    final pet = activePet;
    final earned = <String>{};
    if (pets.isNotEmpty) earned.add('Pet Lover');
    if ((pet?['happiness'] as int? ?? 0) >= 95) {
      earned.add('Happy Companion');
    }
    if (decorations.isNotEmpty) earned.add('Village Builder');
    if (pets.length >= 5) earned.add('Master Collector');
    if ((dailyCounts['feed'] ?? 0) > 0 &&
        (dailyCounts['play'] ?? 0) > 0 &&
        (dailyCounts['bath'] ?? 0) > 0) {
      earned.add('Daily Care Expert');
    }
    for (final title in earned) {
      if (claimedAchievements.add(title)) {
        coins += 40;
        message = 'Achievement unlocked: $title! +40 coins';
      }
    }
  }
}

Future<GameNotifier> createGame() async {
  await Hive.initFlutter();
  final game = GameNotifier(await Hive.openBox<dynamic>('mew_game'));
  await game.load();
  return game;
}
