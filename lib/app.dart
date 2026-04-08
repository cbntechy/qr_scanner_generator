import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/app_provider.dart';
import 'screens/scanner_screen.dart';
import 'screens/generator_screen.dart';
import 'screens/history_screen.dart';

/// Root widget — sets up Material 3 theming, dark/light mode, and bottom nav.
class QuickQRApp extends ConsumerWidget {
  const QuickQRApp({super.key});

  // ── Colour seed ──────────────────────────────────────────────────────────
  static const _seedColor = Color(0xFF6C63FF); // Modern indigo-purple

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Quick QR',
      debugShowCheckedModeBanner: false,

      // ── Light theme ─────────────────────────────────────────────────────
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        // Rounded card / sheet / dialog shapes
        cardTheme: CardThemeData(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),

      // ── Dark theme ──────────────────────────────────────────────────────
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),

      themeMode: themeMode,
      home: const _AppShell(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// App shell — AppBar + Body + BottomNavigationBar
// ─────────────────────────────────────────────────────────────────────────────

class _AppShell extends ConsumerWidget {
  const _AppShell();

  /// The three tab bodies.
  static const _screens = <Widget>[
    ScannerScreen(),
    GeneratorScreen(),
    HistoryScreen(),
  ];

  /// Labels & icons for the nav bar.
  static const _destinations = <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.qr_code_scanner_outlined),
      selectedIcon: Icon(Icons.qr_code_scanner_rounded),
      label: 'Scanner',
    ),
    NavigationDestination(
      icon: Icon(Icons.qr_code_2_outlined),
      selectedIcon: Icon(Icons.qr_code_2_rounded),
      label: 'Generator',
    ),
    NavigationDestination(
      icon: Icon(Icons.history_outlined),
      selectedIcon: Icon(Icons.history_rounded),
      label: 'History',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(currentTabProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      // ── App bar ──────────────────────────────────────────────────────────
      appBar: currentTab == 0
          ? null // Scanner screen gets a full-bleed camera preview
          : AppBar(
              title: Text(
                'Quick QR',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              centerTitle: false,
              actions: [
                // Theme toggle
                IconButton(
                  icon: Icon(
                    ref.watch(themeModeProvider) == ThemeMode.dark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                  ),
                  tooltip: 'Toggle theme',
                  onPressed: () {
                    final current = ref.read(themeModeProvider);
                    ref.read(themeModeProvider.notifier).state =
                        current == ThemeMode.dark
                            ? ThemeMode.light
                            : ThemeMode.dark;
                  },
                ),
                // Settings placeholder
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: 'Settings',
                  onPressed: () {
                    // TODO: open settings screen
                  },
                ),
              ],
            ),

      // ── Body (indexed stack keeps tab state alive) ────────────────────
      body: IndexedStack(
        index: currentTab,
        children: _screens,
      ),

      // ── Bottom navigation ─────────────────────────────────────────────
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentTab,
        onDestinationSelected: (index) {
          ref.read(currentTabProvider.notifier).state = index;
        },
        destinations: _destinations,
        animationDuration: const Duration(milliseconds: 400),
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      ),

      // ── FAB on Generator tab ──────────────────────────────────────────
      floatingActionButton: currentTab == 1
          ? FloatingActionButton.extended(
              onPressed: () {
                // Trigger generate via a global key or callback.
                // For now the inline button handles it — this FAB is a
                // convenient secondary shortcut.
                // TODO: wire up with a GlobalKey<GeneratorScreenState>
              },
              icon: const Icon(Icons.qr_code_2_rounded),
              label: const Text('Generate'),
            )
          : null,
    );
  }
}
