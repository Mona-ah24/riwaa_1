import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_outlined, 'الرئيسية'),
      (Icons.menu_book_outlined, 'المصحف'),
      (Icons.auto_awesome_outlined, 'الأذكار'),
      (Icons.blur_circular_outlined, 'السبحة'),
      (Icons.schedule_outlined, 'المواقيت'),
    ];
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          for (final (icon, label) in items)
            NavigationDestination(icon: Icon(icon), label: label),
        ],
      ),
    );
  }
}
