import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Kerangka 4 tab utama (Beranda, Transaksi, Laporan, Profil) dengan bottom
/// navigation. Tiap tab menyimpan state & posisi scroll-nya sendiri.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_rounded),
            selectedIcon: Icon(Icons.swap_horiz_rounded),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

/// Menumpuk semua tab dan memudarkan tab aktif secara halus ketika berpindah.
/// Semua tab tetap hidup sehingga state & posisi scroll-nya terjaga.
/// [DITAMBAH v1] Transisi antar tab.
class FadeBranchContainer extends StatelessWidget {
  const FadeBranchContainer({super.key, required this.currentIndex, required this.children});

  final int currentIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < children.length; i++)
          AnimatedOpacity(
            opacity: i == currentIndex ? 1 : 0,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOut,
            child: AnimatedSlide(
              offset: i == currentIndex ? Offset.zero : const Offset(0, 0.012),
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOut,
              child: IgnorePointer(
                ignoring: i != currentIndex,
                child: TickerMode(enabled: i == currentIndex, child: children[i]),
              ),
            ),
          ),
      ],
    );
  }
}
