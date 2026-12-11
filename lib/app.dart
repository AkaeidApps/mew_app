import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'data/game_state.dart';

const ink = Color(0xFF2C2638);
const lavender = Color(0xFF8B6BFF);
const mint = Color(0xFF48C79C);
const pink = Color(0xFFFF85B3);
const cream = Color(0xFFFAF7F2);
const peach = Color(0xFFFFC078);

extension MewThemeX on BuildContext {
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get textPrimary => isDark ? const Color(0xFFF4F0FD) : const Color(0xFF2C2638);
  Color get textSecondary => isDark ? const Color(0xFFAFA7C1) : const Color(0xFF6E6682);
  Color get cardBg => isDark ? const Color(0xFF242133) : Colors.white;
  Color get chipBg => isDark ? const Color(0xFF29253B) : const Color(0xFFECE7FF);
  Color get borderTheme => isDark ? const Color(0xFF36314A) : const Color(0xFFF0ECF4);
  Color get progressBg => isDark ? const Color(0xFF332E47) : const Color(0xFFECE8F3);
}

final gameProvider = ChangeNotifierProvider<GameNotifier>((ref) {
  throw StateError('The game state is initialized before the app starts.');
});

final routerProvider = Provider<GoRouter>((ref) {
  final game = ref.read(gameProvider);
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: game,
    redirect: (context, state) {
      final path = state.matchedLocation;
      if (path == '/onboarding' && game.introSeen) {
        return game.onboarded ? '/home' : '/adopt';
      }
      if (path == '/adopt' && game.onboarded) return '/home';
      if (path == '/adopt' && !game.introSeen) return '/onboarding';
      if (path == '/home' && !game.onboarded) {
        return game.introSeen ? '/adopt' : '/onboarding';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/adopt',
        builder: (context, state) => const AdoptionScreen(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/care',
        builder: (context, state) => const PetCareScreen(),
      ),
    ],
  );
});

class MewApp extends ConsumerWidget {
  const MewApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final mode = switch (game.themeMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return MaterialApp.router(
      title: 'MEW — Your Little World of Virtual Friends',
      debugShowCheckedModeBanner: false,
      themeMode: mode,
      theme: _theme(false),
      darkTheme: _theme(true),
      routerConfig: ref.watch(routerProvider),
    );
  }
}

ThemeData _theme(bool dark) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF7C5CFF),
    brightness: dark ? Brightness.dark : Brightness.light,
  ).copyWith(
    primary: dark ? const Color(0xFFC8B8FF) : const Color(0xFF7C5CFF),
    onPrimary: dark ? const Color(0xFF1F1A30) : Colors.white,
    secondary: dark ? const Color(0xFF7CE0B8) : const Color(0xFF38B28B),
    onSecondary: dark ? const Color(0xFF102820) : Colors.white,
    surface: dark ? const Color(0xFF1E1B2B) : const Color(0xFFFAF7F2),
    onSurface: dark ? const Color(0xFFF4F0FD) : const Color(0xFF2C2638),
    onSurfaceVariant: dark ? const Color(0xFFAFA7C1) : const Color(0xFF6E6682),
    surfaceContainerHigh: dark ? const Color(0xFF28243A) : Colors.white,
  );

  final textPrimary = dark ? const Color(0xFFF4F0FD) : const Color(0xFF2C2638);
  final textSecondary = dark ? const Color(0xFFAFA7C1) : const Color(0xFF6E6682);

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF13111C) : const Color(0xFFFAF7F2),
    brightness: dark ? Brightness.dark : Brightness.light,
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w900,
        color: textPrimary,
        letterSpacing: -0.7,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w900,
        color: textPrimary,
        letterSpacing: -0.5,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        color: textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        height: 1.35,
        color: textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 13,
        height: 1.35,
        color: textSecondary,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: dark ? 0 : 2,
      shadowColor: dark ? Colors.transparent : Colors.black.withValues(alpha: 0.05),
      color: dark ? const Color(0xFF242133) : Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      foregroundColor: textPrimary,
      iconTheme: IconThemeData(color: textPrimary),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: dark ? const Color(0xFF1F1C2E) : Colors.white,
      modalBackgroundColor: dark ? const Color(0xFF1F1C2E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: dark ? const Color(0xFF242133) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w900,
        color: textPrimary,
      ),
      contentTextStyle: TextStyle(
        fontSize: 14,
        color: textSecondary,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return dark ? const Color(0xFF7C5CFF) : const Color(0xFF7C5CFF);
          }
          return dark ? const Color(0xFF2A273D) : const Color(0xFFECE7F5);
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return textPrimary;
        }),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: dark ? const Color(0xFF29253B) : const Color(0xFFECE7FF),
      selectedColor: dark ? const Color(0xFF7C5CFF) : const Color(0xFF7C5CFF),
      secondarySelectedColor: dark ? const Color(0xFF7C5CFF) : const Color(0xFF7C5CFF),
      labelStyle: TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
      secondaryLabelStyle: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      side: BorderSide.none,
    ),
  );
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat(reverse: true);
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1700), () {
      if (!mounted) return;
      final game = ProviderScope.containerOf(context).read(gameProvider);
      context.go(
        game.onboarded
            ? '/home'
            : game.introSeen
            ? '/adopt'
            : '/onboarding',
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF1D1730), Color(0xFF2A1B2E), Color(0xFF1B1626)]
                : const [Color(0xFFEAE3FF), Color(0xFFFFE5F0), Color(0xFFFFF3DE)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, -7 * _controller.value),
                  child: child,
                ),
                child: const PetPortrait(
                  emoji: '🐱',
                  tint: Colors.white,
                  size: 164,
                  shadow: true,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'MEW',
                style: TextStyle(
                  fontSize: 45,
                  fontWeight: FontWeight.w900,
                  color: context.textPrimary,
                  letterSpacing: 6,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Your Little World of Virtual Friends',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.textSecondary,
                ),
              ),
              const SizedBox(height: 34),
              SizedBox(
                width: 46,
                child: LinearProgressIndicator(
                  minHeight: 5,
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                  color: lavender,
                  backgroundColor: isDark ? Colors.white24 : Colors.white70,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Making a little magic…',
                style: TextStyle(
                  color: context.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  int index = 0;
  final titles = [
    'Meet your new best friend',
    'Feed, play and care',
    'Build your dream pet village',
  ];
  final subtitles = [
    'A tiny friend with a very big heart is waiting to meet you.',
    'Every little moment together helps your new friend grow.',
    'Make a cozy home for all the lovely friends you’ll meet.',
  ];
  final emojis = ['🐱', '🧸', '🏡'];

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (index < 2) {
      setState(() => index++);
      _page.animateToPage(
        index,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      await ProviderScope.containerOf(context).read(gameProvider).finishIntro();
      if (mounted) context.go('/adopt');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final tints = [
      isDark ? const Color(0xFF422837) : const Color(0xFFFFE1EF),
      isDark ? const Color(0xFF2F294D) : const Color(0xFFE2DCFF),
      isDark ? const Color(0xFF233A30) : const Color(0xFFD8F2E6),
    ];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'MEW',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      fontSize: 20,
                      color: context.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      await ProviderScope.containerOf(context)
                          .read(gameProvider)
                          .finishIntro();
                      if (context.mounted) context.go('/adopt');
                    },
                    child: const Text('Skip'),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _page,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 3,
                  onPageChanged: (value) => setState(() => index = value),
                  itemBuilder: (context, i) => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PetPortrait(
                        emoji: emojis[i],
                        tint: tints[i],
                        size: 250,
                        shadow: true,
                      ),
                      const SizedBox(height: 36),
                      Text(
                        titles[i],
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Text(
                          subtitles[i],
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: context.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: i == index ? 24 : 8,
                    decoration: BoxDecoration(
                      color: i == index
                          ? lavender
                          : (isDark ? const Color(0xFF3B354F) : const Color(0xFFE1DCE9)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: index == 2 ? 'Choose my first pet' : 'Continue',
                icon: Icons.arrow_forward_rounded,
                onTap: _continue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdoptionScreen extends StatefulWidget {
  const AdoptionScreen({super.key});
  @override
  State<AdoptionScreen> createState() => _AdoptionScreenState();
}

class _AdoptionScreenState extends State<AdoptionScreen> {
  int selected = 0;
  final petName = TextEditingController();
  final playerName = TextEditingController();
  @override
  void dispose() {
    petName.dispose();
    playerName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final kind = petCatalog[selected];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 6),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.go('/onboarding'),
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'A friend for life',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        color: context.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Choose your very first MEW friend. Your first snack is on us!',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
            const SizedBox(height: 13),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                itemCount: 4,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 13,
                  crossAxisSpacing: 13,
                  childAspectRatio: 1.04,
                ),
                itemBuilder: (context, i) {
                  final pet = petCatalog[i];
                  final chosen = selected == i;
                  return GestureDetector(
                    onTap: () => setState(() => selected = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      decoration: BoxDecoration(
                        color: chosen
                            ? Color(pet.tint).withValues(alpha: isDark ? 0.35 : 1.0)
                            : context.cardBg,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: chosen
                              ? lavender
                              : (isDark ? const Color(0xFF36314A) : const Color(0xFFF0ECF4)),
                          width: chosen ? 2.5 : 1,
                        ),
                        boxShadow: chosen
                            ? [
                                BoxShadow(
                                  color: lavender.withValues(alpha: .18),
                                  blurRadius: 16,
                                  offset: const Offset(0, 7),
                                ),
                              ]
                            : [],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PetPortrait(
                            emoji: pet.emoji,
                            tint: Colors.white.withValues(alpha: isDark ? .3 : .8),
                            size: 93,
                          ),
                          const SizedBox(height: 7),
                          Text(
                            '${pet.name} the ${pet.species}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: context.textPrimary,
                            ),
                          ),
                          Text(
                            i == selected ? 'Your new bestie ✨' : 'Tap to meet',
                            style: TextStyle(
                              color: context.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 3, 22, 20),
              child: Column(
                children: [
                  TextField(
                    controller: petName,
                    textCapitalization: TextCapitalization.words,
                    decoration: _input(
                      context,
                      'Give ${kind.name} a name',
                      Icons.edit_rounded,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: playerName,
                    textCapitalization: TextCapitalization.words,
                    decoration: _input(
                      context,
                      'Your nickname (optional)',
                      Icons.face_rounded,
                    ),
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    label: 'Adopt ${kind.name}!',
                    icon: Icons.favorite_rounded,
                    onTap: () async {
                      await ProviderScope.containerOf(context)
                          .read(gameProvider)
                          .finishAdoption(kind, petName.text, playerName.text);
                      if (context.mounted) context.go('/home');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

InputDecoration _input(BuildContext context, String hint, IconData icon) {
  final isDark = context.isDark;
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: context.textSecondary),
    prefixIcon: Icon(icon, color: lavender),
    filled: true,
    fillColor: isDark ? const Color(0xFF242133) : Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(17),
      borderSide: BorderSide(
        color: isDark ? const Color(0xFF36314A) : Colors.transparent,
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(17),
      borderSide: BorderSide(
        color: isDark ? const Color(0xFF36314A) : Colors.transparent,
      ),
    ),
  );
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  static const labels = ['Home', 'Pets', 'Village', 'Shop', 'Profile'];
  static const icons = [
    Icons.home_rounded,
    Icons.pets_rounded,
    Icons.park_rounded,
    Icons.storefront_rounded,
    Icons.person_rounded,
  ];
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final isDark = context.isDark;
    final views = [
      const DashboardPage(),
      const PetsPage(),
      const VillagePage(),
      const ShopPage(),
      const ProfilePage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 37,
              height: 37,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2B2544) : const Color(0xFFEAE3FF),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.waving_hand_rounded,
                color: lavender,
                size: 21,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _greeting(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.textSecondary,
                    ),
                  ),
                  Text(
                    game.nickname,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: context.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            _CurrencyPill(icon: '🪙', amount: game.coins),
            const SizedBox(width: 7),
            _CurrencyPill(icon: '💎', amount: game.gems),
            const SizedBox(width: 6),
            IconButton(
              onPressed: () => showSettings(context, game),
              icon: Icon(Icons.settings_outlined, color: context.textPrimary),
            ),
          ],
        ),
      ),
      body: IndexedStack(index: game.tab, children: views),
      bottomNavigationBar: NavigationBar(
        selectedIndex: game.tab,
        onDestinationSelected: game.setTab,
        height: 70,
        backgroundColor: isDark ? const Color(0xFF191726) : Colors.white,
        indicatorColor: isDark ? const Color(0xFF382F58) : const Color(0xFFECE7FF),
        destinations: List.generate(
          5,
          (i) => NavigationDestination(icon: Icon(icons[i]), label: labels[i]),
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    return hour < 12
        ? 'Good morning'
        : hour < 18
        ? 'Good afternoon'
        : 'Good evening';
  }
}

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final pet = game.activePet;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        const _SectionTitle('Your little world', trailing: 'DAY 01'),
        const SizedBox(height: 12),
        if (pet != null)
          _PetScene(pet: pet, onPet: () => context.push('/care'))
        else
          const SizedBox.shrink(),
        const SizedBox(height: 15),
        if (pet != null)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final action in const ['Feed', 'Play', 'Sleep', 'Bath'])
                _QuickAction(
                  label: action,
                  icon: switch (action) {
                    'Feed' => Icons.restaurant_rounded,
                    'Play' => Icons.sports_basketball_rounded,
                    'Sleep' => Icons.bedtime_rounded,
                    _ => Icons.bathtub_rounded,
                  },
                  color: switch (action) {
                    'Feed' => const Color(0xFFFFE9BE),
                    'Play' => const Color(0xFFE8E1FF),
                    'Sleep' => const Color(0xFFDCE8FF),
                    _ => const Color(0xFFD8F4E7),
                  },
                  onTap: () => _feedback(context, game, action),
                ),
            ],
          ),
        const SizedBox(height: 20),
        _SectionTitle(
          'A little gift for you',
          trailing: 'DAY ${game.streak == 0 ? 1 : game.streak} STREAK',
        ),
        const SizedBox(height: 10),
        _RewardCard(
          claimed: game.lastRewardDate == _today(),
          onTap: () async {
            await game.claimReward();
            if (!context.mounted) return;
            _toast(context, game.message);
          },
        ),
        const SizedBox(height: 20),
        _SectionTitle(
          'Today’s little goals',
          trailing: 'VIEW ALL',
          onTrailing: () => game.setTab(4),
        ),
        const SizedBox(height: 9),
        _MissionPreview(game: game),
        const SizedBox(height: 20),
        _SectionTitle('Your friends', trailing: '${game.pets.length} / 8'),
        const SizedBox(height: 9),
        SizedBox(
          height: 105,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              ...game.pets.map(
                (p) => _FriendChip(
                  pet: p,
                  active: p['id'] == game.activePetId,
                  onTap: () => game.setActive(p['id'] as String),
                ),
              ),
              const _AddFriendChip(),
            ],
          ),
        ),
        const SizedBox(height: 17),
        _VillageBanner(onTap: () => game.setTab(2)),
      ],
    );
  }
}

class _PetScene extends StatelessWidget {
  const _PetScene({required this.pet, required this.onPet});
  final Map<String, dynamic> pet;
  final VoidCallback onPet;
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final happiness = pet['happiness'] as int;
    return GestureDetector(
      onTap: onPet,
      child: Container(
        height: 253,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF2B2347), Color(0xFF381F37)]
                : const [Color(0xFFECE7FF), Color(0xFFFFE5EF)],
          ),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 18,
              left: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pet['name'] as String,
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    '${pet['species']} · Level ${pet['level']}',
                    style: TextStyle(
                      color: context.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 18,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: (isDark ? const Color(0xFF1E1B2B) : Colors.white)
                      .withValues(alpha: .8),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  '♡  $happiness%',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: context.textPrimary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 18,
              bottom: 24,
              child: Row(
                children: [
                  const Icon(
                    Icons.wb_sunny_rounded,
                    color: Color(0xFFFFC56D),
                    size: 17,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'A perfect day to play!',
                    style: TextStyle(
                      color: context.textSecondary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 26,
              right: 20,
              child: Container(
                width: 158,
                height: 25,
                decoration: BoxDecoration(
                  color: (isDark ? Colors.black : Colors.white).withValues(alpha: .3),
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ),
            Positioned(
              bottom: 34,
              right: 36,
              child: TweenAnimationBuilder<double>(
                key: ValueKey('${pet['id']}-${pet['animation']}'),
                tween: Tween(begin: .78, end: 1),
                duration: const Duration(milliseconds: 420),
                curve: Curves.elasticOut,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: PetPortrait(
                  emoji: pet['emoji'] as String,
                  tint: Color((pet['tint'] as num).toInt()),
                  size: 156,
                  shadow: true,
                ),
              ),
            ),
            const Positioned(
              top: 72,
              right: 40,
              child: Text(
                '✦',
                style: TextStyle(fontSize: 24, color: Colors.white),
              ),
            ),
            const Positioned(
              top: 105,
              right: 26,
              child: Text(
                '✧',
                style: TextStyle(fontSize: 17, color: Color(0xFFFFD780)),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 64,
              child: _TinyStatus(pet: pet),
            ),
          ],
        ),
      ),
    );
  }
}

class _TinyStatus extends StatelessWidget {
  const _TinyStatus({required this.pet});
  final Map<String, dynamic> pet;
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    const entries = [('hunger', '🍓'), ('energy', '⚡'), ('cleanliness', '🫧')];
    return Row(
      children: [
        for (final entry in entries)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: LinearProgressIndicator(
                  value:
                      (entry.$1 == 'hunger'
                          ? 100 - (pet[entry.$1] as int)
                          : pet[entry.$1] as int) /
                      100,
                  minHeight: 8,
                  color: entry.$1 == 'hunger'
                      ? pink
                      : entry.$1 == 'energy'
                      ? peach
                      : mint,
                  backgroundColor: isDark
                      ? Colors.black.withValues(alpha: .4)
                      : Colors.white.withValues(alpha: .8),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return SizedBox(
      width: (MediaQuery.sizeOf(context).width - 48) / 4,
      child: Material(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(19),
        child: InkWell(
          borderRadius: BorderRadius.circular(19),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Column(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isDark ? color.withValues(alpha: 0.25) : color,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    icon,
                    color: isDark ? color : const Color(0xFF2C2638),
                    size: 21,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: context.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RewardCard extends StatelessWidget {
  const _RewardCard({required this.claimed, required this.onTap});
  final bool claimed;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF382A1C) : const Color(0xFFFFEBD0),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 49,
            height: 49,
            decoration: BoxDecoration(
              color: (isDark ? const Color(0xFF4D3925) : Colors.white)
                  .withValues(alpha: .7),
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Center(
              child: Text('🎁', style: TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily cuddle bonus',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'A little treat for showing up ✨',
                  style: TextStyle(fontSize: 12, color: context.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 39,
            child: FilledButton(
              onPressed: claimed ? null : onTap,
              style: FilledButton.styleFrom(
                backgroundColor: isDark ? const Color(0xFFC8B8FF) : ink,
                foregroundColor: isDark ? const Color(0xFF1F1A30) : Colors.white,
                disabledBackgroundColor: isDark ? const Color(0xFF3B354D) : const Color(0xFFB5ADB9),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: Text(claimed ? 'Collected' : 'Collect'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MissionPreview extends StatelessWidget {
  const _MissionPreview({required this.game});
  final GameNotifier game;
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    const id = 'feed';
    final ready = game.missionReady(id);
    final claimed = game.claimedMissions.contains(id);
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF3A2D1F) : const Color(0xFFFFEAC8),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.restaurant_rounded,
              color: Color(0xFFCE9150),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Feed a hungry friend',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Give your pet a tasty snack · +25 🪙',
                  style: TextStyle(fontSize: 11, color: context.textSecondary),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: ready && !claimed
                ? () async {
                    await game.claimMission(id);
                    if (!context.mounted) return;
                    _toast(context, game.message);
                  }
                : null,
            child: Text(
              claimed
                  ? 'Done ✓'
                  : ready
                  ? 'Claim'
                  : '0/1',
            ),
          ),
        ],
      ),
    );
  }
}

class PetsPage extends ConsumerWidget {
  const PetsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final isDark = context.isDark;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const _SectionTitle('Your pet family', trailing: 'COLLECTION'),
        const SizedBox(height: 4),
        Text(
          'Every friend has their own little personality.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        for (final pet in game.pets)
          Padding(
            padding: const EdgeInsets.only(bottom: 11),
            child: _PetRow(
              pet: pet,
              active: game.activePetId == pet['id'],
              onSelect: () => game.setActive(pet['id'] as String),
              onRename: () => _rename(context, game, pet),
              onFavorite: () => game.toggleFavorite(pet['id'] as String),
            ),
          ),
        const SizedBox(height: 8),
        _CollectionGrid(game: game, onAdopt: () => game.setTab(3)),
        const SizedBox(height: 18),
        Card(
          color: isDark ? const Color(0xFF28243A) : const Color(0xFFECE7FF),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text('🎒', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Bag: ${game.inventory['food'] ?? 0} snacks · ${game.inventory['drink'] ?? 0} drinks · ${game.inventory['toy'] ?? 0} toys',
                    style: TextStyle(
                      color: context.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _rename(
    BuildContext context,
    GameNotifier game,
    Map<String, dynamic> pet,
  ) async {
    final controller = TextEditingController(text: pet['name'] as String);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('A new name?'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: _input(context, 'Pet name', Icons.edit_rounded),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              game.renamePet(pet['id'] as String, controller.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
  }
}

class _PetRow extends StatelessWidget {
  const _PetRow({
    required this.pet,
    required this.active,
    required this.onSelect,
    required this.onRename,
    required this.onFavorite,
  });
  final Map<String, dynamic> pet;
  final bool active;
  final VoidCallback onSelect, onRename, onFavorite;
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: active ? lavender : (isDark ? const Color(0xFF36314A) : Colors.transparent),
          width: 1.8,
        ),
      ),
      child: Row(
        children: [
          PetPortrait(
            emoji: pet['emoji'] as String,
            tint: Color((pet['tint'] as num).toInt()),
            size: 65,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pet['name'] as String,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: context.textPrimary,
                  ),
                ),
                Text(
                  '${pet['species']} · Level ${pet['level']}',
                  style: TextStyle(fontSize: 12, color: context.textSecondary),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 5,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: ((pet['xp'] as int) / ((pet['level'] as int) * 35))
                          .clamp(0, 1)
                          .toDouble(),
                      color: lavender,
                      backgroundColor: context.progressBg,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onFavorite,
            icon: Icon(
              pet['favorite'] == true
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: pink,
            ),
          ),
          IconButton(
            onPressed: onRename,
            icon: Icon(Icons.edit_outlined, size: 20, color: context.textSecondary),
          ),
          const SizedBox(width: 4),
          active
              ? const Icon(Icons.check_circle_rounded, color: lavender)
              : TextButton(onPressed: onSelect, child: const Text('Choose')),
        ],
      ),
    );
  }
}

class _CollectionGrid extends StatelessWidget {
  const _CollectionGrid({required this.game, required this.onAdopt});
  final GameNotifier game;
  final VoidCallback onAdopt;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _SectionTitle('Friends to meet'),
      const SizedBox(height: 10),
      Wrap(
        spacing: 9,
        runSpacing: 9,
        children: [
          for (final kind in petCatalog)
            GestureDetector(
              onTap: () async {
                final existing = game.pets.where(
                  (p) => p['species'] == kind.species,
                );
                if (existing.isNotEmpty) {
                  await game.setActive(existing.first['id'] as String);
                  if (!context.mounted) return;
                  _toast(context, '${kind.name} is ready for a cuddle!');
                } else {
                  await game.buy('pet_${kind.species}', kind.price, 'coins');
                  if (!context.mounted) return;
                  _toast(context, game.message);
                }
              },
              child: Container(
                width: (MediaQuery.sizeOf(context).width - 49) / 2,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    PetPortrait(
                      emoji: kind.emoji,
                      tint: Color(kind.tint),
                      size: 51,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            kind.species,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: context.textPrimary,
                            ),
                          ),
                          Text(
                            game.pets.any((p) => p['species'] == kind.species)
                                ? 'Tap to visit'
                                : 'Adopt · ${kind.price} 🪙',
                            style: TextStyle(
                              fontSize: 10,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

class VillagePage extends ConsumerWidget {
  const VillagePage({super.key});
  static const places = [
    ('Pet home', '🏠', 'A cozy place to snooze', 0xFFFFD6E7),
    ('Flower garden', '🌷', 'Grow a little happiness', 0xFFD8F2E6),
    ('Playground', '🎠', 'Wiggles and giggles', 0xFFFFE8BB),
    ('Care clinic', '🩺', 'For a little extra care', 0xFFE4E0FF),
    ('Training nook', '🏅', 'Practice new tricks', 0xFFDCEBFF),
    ('Market lane', '🍓', 'Treats for every friend', 0xFFFFE0D4),
  ];
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final isDark = context.isDark;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const _SectionTitle('Mewberry village', trailing: '☀︎ SUNNY'),
        const SizedBox(height: 4),
        Text(
          'A sweet little place to call home.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 14),
        Container(
          height: 280,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? const [Color(0xFF1E3A33), Color(0xFF29442A)]
                  : const [Color(0xFFBDE8DF), Color(0xFFE1F4D2)],
            ),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 16,
                right: 20,
                child: Container(
                  width: 47,
                  height: 47,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF524424) : const Color(0xFFFFE3A4),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 74,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF234C28) : const Color(0xFF9ED59F),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(26),
                    ),
                  ),
                ),
              ),
              for (var i = 0; i < places.length; i++)
                Positioned(
                  left: 13.0 + (i % 3) * 113,
                  top: 79 + (i ~/ 3) * 95,
                  child: _VillageBuilding(
                    emoji: places[i].$2,
                    title: places[i].$1,
                    color: Color(places[i].$4),
                    onTap: () =>
                        _placeInfo(context, places[i].$1, places[i].$3),
                  ),
                ),
              Positioned(
                left: 14,
                bottom: 12,
                child: Text(
                  '🌼    🌳    🌷        🌳    🌼',
                  style: TextStyle(
                    fontSize: 23,
                    color: Colors.white.withValues(alpha: .9),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const _SectionTitle('Make it yours'),
        const SizedBox(height: 4),
        Text(
          'Little details make a lovely home.',
          style: TextStyle(fontSize: 12, color: context.textSecondary),
        ),
        const SizedBox(height: 10),
        for (final item in [
          ('decor_flower', 'Flower patch', '🌷', 35),
          ('decor_lantern', 'Star lantern', '🏮', 55),
          ('decor_fountain', 'Tiny fountain', '⛲', 90),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Text(item.$3, style: const TextStyle(fontSize: 27)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.$2,
                      style: TextStyle(
                        color: context.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (game.decorations.contains(item.$1))
                    const Text(
                      'Placed ✓',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  else
                    FilledButton.tonal(
                      onPressed: () async {
                        await game.buy(item.$1, item.$4, 'coins');
                        if (!context.mounted) return;
                        _toast(context, game.message);
                      },
                      child: Text('🪙 ${item.$4}'),
                    ),
                ],
              ),
            ),
          ),
        if (game.decorations.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Placed in your village: ${game.decorations.length} lovely decoration${game.decorations.length == 1 ? '' : 's'} ✨',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }

  void _placeInfo(BuildContext context, String title, String desc) =>
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text('$desc. Your friends are always welcome here!'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Lovely!'),
            ),
          ],
        ),
      );
}

class _VillageBuilding extends StatelessWidget {
  const _VillageBuilding({
    required this.emoji,
    required this.title,
    required this.color,
    required this.onTap,
  });
  final String emoji, title;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 77,
            height: 67,
            decoration: BoxDecoration(
              color: isDark ? color.withValues(alpha: 0.3) : color,
              borderRadius: BorderRadius.circular(19),
              border: Border.all(
                color: isDark ? const Color(0xFF4A4460) : Colors.white,
                width: 3,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22302B43),
                  blurRadius: 9,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 33)),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: (isDark ? const Color(0xFF1E1B2B) : Colors.white)
                  .withValues(alpha: .9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: context.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ShopPage extends ConsumerStatefulWidget {
  const ShopPage({super.key});
  @override
  ConsumerState<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends ConsumerState<ShopPage> {
  int category = 0;
  bool inventory = false;
  static const categories = ['Everything', 'Food', 'Care', 'Decor', 'Pets'];
  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    final products = <_Product>[
      const _Product(
        'food',
        'Berry bites',
        'A happy tummy in every bite',
        '🍓',
        18,
        item: 'food',
        category: 1,
      ),
      const _Product(
        'drink',
        'Dewdrop drink',
        'A sip of sunny freshness',
        '🧃',
        14,
        item: 'drink',
        category: 1,
      ),
      const _Product(
        'toy',
        'Bouncy ball',
        'For zoomies and giggles',
        '🟣',
        28,
        item: 'toy',
        category: 1,
      ),
      const _Product(
        'medicine',
        'Honey tonic',
        'A little boost when needed',
        '🧴',
        42,
        item: 'medicine',
        category: 2,
      ),
      const _Product(
        'decor_plant',
        'Potted sprout',
        'A leafy friend for home',
        '🪴',
        30,
        category: 3,
      ),
      for (final kind in petCatalog)
        _Product(
          'pet_${kind.species}',
          '${kind.name} the ${kind.species}',
          'A new friend for your family',
          kind.emoji,
          kind.price,
          category: 4,
        ),
    ];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            const Expanded(child: _SectionTitle('The little shop')),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Shop')),
                ButtonSegment(value: true, label: Text('Bag')),
              ],
              selected: {inventory},
              onSelectionChanged: (set) =>
                  setState(() => inventory = set.first),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          inventory
              ? 'Everything you have tucked away.'
              : 'Find something lovely for your world.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 13),
        if (!inventory)
          Wrap(
            spacing: 7,
            children: List.generate(
              categories.length,
              (i) => ChoiceChip(
                label: Text(categories[i]),
                selected: category == i,
                onSelected: (_) => setState(() => category = i),
              ),
            ),
          ),
        const SizedBox(height: 12),
        if (inventory)
          ..._inventoryRows(game)
        else
          ...products
              .where((p) => category == 0 || p.category == category)
              .map(
                (product) => _ProductCard(
                  product: product,
                  owned: product.item == null
                      ? false
                      : (game.inventory[product.item] ?? 0) > 0,
                  onBuy: () async {
                    await game.buy(
                      product.id,
                      product.price,
                      'coins',
                      item: product.item,
                    );
                    if (!context.mounted) return;
                    _toast(context, game.message);
                  },
                ),
              ),
        if (!inventory && category == 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'You have ${game.inventory.values.fold<int>(0, (a, b) => a + b)} items in your bag.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _inventoryRows(GameNotifier game) {
    const meta = {
      'food': ('Berry bites', '🍓'),
      'drink': ('Dewdrop drinks', '🧃'),
      'toy': ('Bouncy balls', '🟣'),
      'medicine': ('Honey tonics', '🧴'),
    };
    if (game.inventory.values.every((count) => count == 0)) {
      return [
        Padding(
          padding: const EdgeInsets.all(35),
          child: Column(
            children: [
              const Text('🎒', style: TextStyle(fontSize: 52)),
              const SizedBox(height: 10),
              Text(
                'Your bag is taking a nap',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                  color: context.textPrimary,
                ),
              ),
              Text(
                'Visit the shop to find a little something.',
                style: TextStyle(color: context.textSecondary),
              ),
            ],
          ),
        ),
      ];
    }
    return [
      for (final entry in game.inventory.entries.where((e) => e.value > 0))
        Container(
          margin: const EdgeInsets.only(bottom: 9),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(19),
          ),
          child: Row(
            children: [
              Text(
                meta[entry.key]?.$2 ?? '🎁',
                style: const TextStyle(fontSize: 30),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  meta[entry.key]?.$1 ?? entry.key,
                  style: TextStyle(
                    color: context.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '× ${entry.value}',
                style: const TextStyle(
                  color: lavender,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
              ),
            ],
          ),
        ),
    ];
  }
}

class _Product {
  const _Product(
    this.id,
    this.name,
    this.description,
    this.emoji,
    this.price, {
    this.item,
    required this.category,
  });
  final String id, name, description, emoji;
  final int price, category;
  final String? item;
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.owned,
    required this.onBuy,
  });
  final _Product product;
  final bool owned;
  final VoidCallback onBuy;
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF382C1E) : const Color(0xFFFFF0DC),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Center(
              child: Text(product.emoji, style: const TextStyle(fontSize: 31)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.w900),
                ),
                Text(
                  product.description,
                  style: TextStyle(fontSize: 11, color: context.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonal(
            onPressed: onBuy,
            child: Text('🪙 ${product.price}'),
          ),
        ],
      ),
    );
  }
}

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final pet = game.activePet;
    final isDark = context.isDark;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(19, 22, 19, 19),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? const [Color(0xFF2B2244), Color(0xFF381F34)]
                  : const [Color(0xFFE9E3FF), Color(0xFFFFE4EF)],
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 39,
                backgroundColor: isDark ? const Color(0xFF1E1B2B) : Colors.white,
                child: Text(game.avatar, style: const TextStyle(fontSize: 43)),
              ),
              const SizedBox(height: 8),
              Text(
                game.nickname,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: context.textPrimary,
                ),
              ),
              Text(
                'Your cozy corner of MEW',
                style: TextStyle(color: context.textSecondary),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 9,
                children: [
                  _StatPill('🐾', '${game.pets.length} pets'),
                  _StatPill('🏆', '${game.claimedAchievements.length} badges'),
                  _StatPill('🔥', '${game.streak} day streak'),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _editPlayerProfile(context, game),
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Edit local profile'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const _SectionTitle('Your little goals'),
        const SizedBox(height: 8),
        for (final mission in [
          ('feed', 'Feed a friend', '🍓'),
          ('play', 'Play together', '🎾'),
          ('bath', 'Freshen up', '🫧'),
          ('village', 'Visit your village', '🏡'),
        ])
          _MissionRow(
            game: game,
            id: mission.$1,
            title: mission.$2,
            emoji: mission.$3,
          ),
        const SizedBox(height: 14),
        const _SectionTitle('Settings & more'),
        const SizedBox(height: 7),
        _ProfileOption(
          icon: Icons.tune_rounded,
          title: 'Game settings',
          subtitle: 'Theme, sound and reminders',
          onTap: () => showSettings(context, game),
        ),
        _ProfileOption(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'Chat with your pet',
          subtitle: 'Your friend has something to say',
          onTap: () => _showChat(context, pet),
        ),
        _ProfileOption(
          icon: Icons.info_outline_rounded,
          title: 'About MEW',
          subtitle: 'A little world, all yours',
          onTap: () => showAbout(context),
        ),
        _ProfileOption(
          icon: Icons.ios_share_rounded,
          title: 'Back up game data',
          subtitle: 'Save your local progress as a file',
          onTap: () => _showExport(context, game),
        ),
        _ProfileOption(
          icon: Icons.file_download_outlined,
          title: 'Restore game backup',
          subtitle: 'Paste a MEW backup from this device',
          onTap: () => _showImport(context, game),
        ),
        _ProfileOption(
          icon: Icons.restart_alt_rounded,
          title: 'Start a fresh world',
          subtitle: 'Reset local game progress',
          onTap: () => _confirmReset(context, game),
        ),
      ],
    );
  }
}

class _MissionRow extends StatelessWidget {
  const _MissionRow({
    required this.game,
    required this.id,
    required this.title,
    required this.emoji,
  });
  final GameNotifier game;
  final String id, title, emoji;
  @override
  Widget build(BuildContext context) {
    final done = game.claimedMissions.contains(id);
    final ready = game.missionReady(id);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.w800),
            ),
          ),
          Text(
            '🪙 25',
            style: TextStyle(
              fontSize: 11,
              color: context.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextButton(
            onPressed: ready && !done
                ? () async {
                    await game.claimMission(id);
                    if (!context.mounted) return;
                    _toast(context, game.message);
                  }
                : null,
            child: Text(
              done
                  ? 'Done ✓'
                  : ready
                  ? 'Claim'
                  : '0/1',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill(this.emoji, this.label);
  final String emoji, label;
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: (isDark ? const Color(0xFF1E1B2B) : Colors.white).withValues(alpha: .75),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Text(
        '$emoji $label',
        style: TextStyle(
          color: context.textPrimary,
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _ProfileOption extends StatelessWidget {
  const _ProfileOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 10),
      leading: CircleAvatar(
        backgroundColor: isDark ? const Color(0xFF2C2645) : const Color(0xFFECE7FF),
        child: Icon(icon, color: lavender),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w800, color: context.textPrimary),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 11, color: context.textSecondary),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: context.textSecondary),
      onTap: onTap,
    );
  }
}

Future<void> _editPlayerProfile(BuildContext context, GameNotifier game) async {
  final controller = TextEditingController(text: game.nickname);
  var selectedAvatar = game.avatar;
  const avatars = ['😊', '😺', '🐻', '🦊', '🐰', '🌼', '🦄', '🐲'];
  await showDialog<void>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: const Text('Your local profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              textCapitalization: TextCapitalization.words,
              decoration: _input(context, 'Nickname (optional)', Icons.edit_rounded),
            ),
            const SizedBox(height: 14),
            Text(
              'Pick a little avatar',
              style: TextStyle(fontWeight: FontWeight.w800, color: context.textPrimary),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final avatar in avatars)
                  ChoiceChip(
                    label: Text(avatar, style: const TextStyle(fontSize: 21)),
                    selected: selectedAvatar == avatar,
                    onSelected: (_) =>
                        setDialogState(() => selectedAvatar = avatar),
                  ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await game.updateProfile(
                nickname: controller.text,
                avatar: selectedAvatar,
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
  controller.dispose();
}

class PetCareScreen extends ConsumerWidget {
  const PetCareScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final pet = game.activePet;
    if (pet == null) {
      return Scaffold(
        body: Center(
          child: Text(
            'Adopt a friend to get started!',
            style: TextStyle(color: context.textPrimary),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${pet['name']}’s care',
          style: TextStyle(fontWeight: FontWeight.w900, color: context.textPrimary),
        ),
        leading: BackButton(
          color: context.textPrimary,
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: PetPortrait(
              emoji: pet['emoji'] as String,
              tint: Color((pet['tint'] as num).toInt()),
              size: 205,
              shadow: true,
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              '${pet['name']} · Level ${pet['level']}',
              style: TextStyle(
                color: context.textPrimary,
                fontWeight: FontWeight.w900,
                fontSize: 23,
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final entry in [
            ('hunger', 'Tummy', Icons.restaurant_rounded, pink),
            ('happiness', 'Happiness', Icons.favorite_rounded, lavender),
            ('energy', 'Energy', Icons.bolt_rounded, peach),
            ('health', 'Health', Icons.health_and_safety_rounded, mint),
            (
              'cleanliness',
              'Freshness',
              Icons.water_drop_rounded,
              const Color(0xFF94D8F1),
            ),
          ])
            _Meter(
              label: entry.$2,
              icon: entry.$3,
              color: entry.$4,
              value: entry.$1 == 'hunger'
                  ? 100 - (pet[entry.$1] as int)
                  : pet[entry.$1] as int,
            ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final action in [
                'Feed',
                'Drink',
                'Play',
                'Sleep',
                'Bath',
                'Train',
                'Heal',
                'Pet',
              ])
                SizedBox(
                  width: (MediaQuery.sizeOf(context).width - 48) / 2,
                  child: FilledButton.tonal(
                    onPressed: () async {
                      await _feedback(context, game, action);
                    },
                    child: Text('${_actionIcon(action)}  $action'),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Meter extends StatelessWidget {
  const _Meter({
    required this.label,
    required this.icon,
    required this.color,
    required this.value,
  });
  final String label;
  final IconData icon;
  final Color color;
  final int value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 9),
        SizedBox(
          width: 88,
          child: Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w800, color: context.textPrimary),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value / 100,
              minHeight: 10,
              color: color,
              backgroundColor: context.progressBg,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Text(
          '$value%',
          style: TextStyle(fontWeight: FontWeight.w800, color: context.textPrimary),
        ),
      ],
    ),
  );
}

class _VillageBanner extends StatelessWidget {
  const _VillageBanner({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Material(
      color: isDark ? const Color(0xFF1F352B) : const Color(0xFFDDF2E7),
      borderRadius: BorderRadius.circular(21),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(21),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              const Text('🏡', style: TextStyle(fontSize: 35)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'A village full of wonder',
                      style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.w900),
                    ),
                    Text(
                      'Visit your cozy little home →',
                      style: TextStyle(color: context.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Text('🌼🌳', style: TextStyle(fontSize: 19)),
            ],
          ),
        ),
      ),
    );
  }
}

class _FriendChip extends StatelessWidget {
  const _FriendChip({
    required this.pet,
    required this.active,
    required this.onTap,
  });
  final Map<String, dynamic> pet;
  final bool active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 83,
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: active ? lavender : (isDark ? const Color(0xFF36314A) : Colors.transparent),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            PetPortrait(
              emoji: pet['emoji'] as String,
              tint: Color((pet['tint'] as num).toInt()),
              size: 53,
            ),
            const SizedBox(height: 2),
            Text(
              pet['name'] as String,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: context.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddFriendChip extends StatelessWidget {
  const _AddFriendChip();
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 76,
    child: Column(
      children: [
        CircleAvatar(
          radius: 27,
          backgroundColor: context.chipBg,
          child: const Icon(Icons.add_rounded, color: lavender),
        ),
        const SizedBox(height: 5),
        Text(
          'Meet one',
          style: TextStyle(
            fontSize: 11,
            color: context.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.trailing, this.onTrailing});
  final String title;
  final String? trailing;
  final VoidCallback? onTrailing;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: TextStyle(
            color: context.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      if (trailing != null)
        GestureDetector(
          onTap: onTrailing,
          child: Text(
            trailing!,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: .7,
              color: lavender,
            ),
          ),
        ),
    ],
  );
}

class _CurrencyPill extends StatelessWidget {
  const _CurrencyPill({required this.icon, required this.amount});
  final String icon;
  final int amount;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: context.cardBg,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Text(
      '$icon $amount',
      style: TextStyle(
        color: context.textPrimary,
        fontWeight: FontWeight.w900,
        fontSize: 11,
      ),
    ),
  );
}

class PetPortrait extends StatelessWidget {
  const PetPortrait({
    super.key,
    required this.emoji,
    required this.tint,
    required this.size,
    this.shadow = false,
  });
  final String emoji;
  final Color tint;
  final double size;
  final bool shadow;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: tint,
      shape: BoxShape.circle,
      boxShadow: shadow
          ? [
              BoxShadow(
                color: const Color(0x22302B43),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ]
          : null,
    ),
    child: Center(
      child: Text(emoji, style: TextStyle(fontSize: size * .57, height: 1.15)),
    ),
  );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? const Color(0xFFC8B8FF) : const Color(0xFF7C5CFF),
          foregroundColor: isDark ? const Color(0xFF1C172E) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
    );
  }
}

String _actionIcon(String action) => switch (action) {
  'Feed' => '🍓',
  'Drink' => '🧃',
  'Play' => '🎾',
  'Sleep' => '🌙',
  'Bath' => '🫧',
  'Train' => '🏅',
  'Heal' => '🩹',
  _ => '💗',
};
Future<void> _feedback(
  BuildContext context,
  GameNotifier game,
  String action,
) async {
  if (game.sound) await SystemSound.play(SystemSoundType.click);
  await game.act(action);
  if (!context.mounted) return;
  _toast(context, game.message);
}

void _toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
}

String _today() {
  final now = DateTime.now();
  return '${now.year}-${now.month}-${now.day}';
}

Future<void> showSettings(BuildContext context, GameNotifier game) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'A few little settings',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: context.textPrimary,
                  ),
                ),
              ),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.palette_outlined),
                title: Text('App appearance'),
                subtitle: Text('Choose your cozy colors'),
              ),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'system', label: Text('System')),
                  ButtonSegment(value: 'light', label: Text('Light')),
                  ButtonSegment(value: 'dark', label: Text('Dark')),
                ],
                selected: {game.themeMode},
                onSelectionChanged: (values) => game.setThemeMode(values.first),
              ),
              SwitchListTile(
                title: const Text('Sound effects'),
                subtitle: const Text('Little sounds around the village'),
                secondary: const Icon(Icons.volume_up_outlined),
                value: game.sound,
                onChanged: (_) => game.toggleSound(),
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Privacy'),
                subtitle: const Text('Your game stays on this device.'),
                onTap: () => showAbout(context),
              ),
            ],
          ),
        ),
      ),
    );

Future<void> showAbout(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('About MEW'),
    content: const Text(
      'MEW is your little offline world of virtual friends. Your pets and progress are saved locally on this device. No account or internet connection is needed to play.',
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Got it'),
      ),
    ],
  ),
);

Future<void> _confirmReset(BuildContext context, GameNotifier game) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Start a fresh world?'),
      content: const Text(
        'This will remove your pets, coins and village from this device. You can’t undo this.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Keep my world'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Start fresh'),
        ),
      ],
    ),
  );
  if (yes == true && context.mounted) {
    await game.reset();
    if (!context.mounted) return;
    context.go('/onboarding');
  }
}

Future<void> _showExport(BuildContext context, GameNotifier game) async {
  final text = await game.exportData();
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Your game backup'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: SelectableText(
            text,
            style: TextStyle(fontSize: 11, color: context.textPrimary),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

Future<void> _showImport(BuildContext context, GameNotifier game) async {
  final controller = TextEditingController();
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Restore your world'),
      content: TextField(
        controller: controller,
        minLines: 3,
        maxLines: 7,
        decoration: _input(
          context,
          'Paste your MEW backup JSON',
          Icons.content_paste_rounded,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Restore'),
        ),
      ],
    ),
  );
  if (result == true && context.mounted) {
    final ok = await game.importData(controller.text);
    if (context.mounted) {
      _toast(
        context,
        ok
            ? 'Your MEW world was restored.'
            : 'That backup could not be read. Your current world is safe.',
      );
    }
  }
  controller.dispose();
}

Future<void> _showChat(BuildContext context, Map<String, dynamic>? pet) async {
  final name = pet?['name'] as String? ?? 'your friend';
  final happiness = pet?['happiness'] as int? ?? 50;
  final line = happiness > 70
      ? 'I’m so glad we get to spend today together! Want to play?'
      : happiness < 35
      ? 'I could use a little cuddle or a snack right now…'
      : 'Have you seen the garden? The flowers are having a lovely day!';
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('A note from $name'),
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pet?['emoji'] as String? ?? '🐾',
            style: const TextStyle(fontSize: 37),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '“$line”',
              style: TextStyle(fontSize: 16, color: context.textPrimary),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Aww!'),
        ),
      ],
    ),
  );
}
