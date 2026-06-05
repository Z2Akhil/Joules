import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'presentation/providers/player_provider.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/search_screen.dart';
import 'presentation/screens/library_screen.dart';
import 'presentation/widgets/mini_player.dart';

class SoundWaveApp extends ConsumerWidget {
  const SoundWaveApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider);
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const _MainScaffold(),
    );
  }
}

class _MainScaffold extends ConsumerStatefulWidget {
  const _MainScaffold();

  @override
  ConsumerState<_MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends ConsumerState<_MainScaffold> {
  int _currentIndex = 0;

  static const _screens = [
    HomeScreen(),
    SearchScreen(),
    LibraryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasTrack = ref.watch(playerProvider).currentTrack != null;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final shadowDark = isDark ? AppColors.darkShadowDark : AppColors.lightShadowDark;
    final shadowLight = isDark ? AppColors.darkShadowLight : AppColors.lightShadowLight;

    return Scaffold(
      backgroundColor: bg,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasTrack) const MiniPlayer(),
          Container(
            decoration: BoxDecoration(
              color: bg,
              boxShadow: [
                BoxShadow(
                    color: shadowDark,
                    offset: const Offset(0, -4),
                    blurRadius: 12),
                BoxShadow(
                    color: shadowLight,
                    offset: const Offset(0, 2),
                    blurRadius: 6),
              ],
            ),
            child: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (i) =>
                  setState(() => _currentIndex = i),
              backgroundColor: bg,
              indicatorColor: AppColors.accent.withValues(alpha: 0.15),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded, color: AppColors.accent),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search_outlined),
                  selectedIcon: Icon(Icons.search_rounded, color: AppColors.accent),
                  label: 'Search',
                ),
                NavigationDestination(
                  icon: Icon(Icons.library_music_outlined),
                  selectedIcon: Icon(Icons.library_music_rounded, color: AppColors.accent),
                  label: 'Library',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
