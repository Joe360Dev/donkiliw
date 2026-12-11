import 'package:flutter/material.dart';
import 'package:donkiliw/pages/collections_page.dart';
import 'package:donkiliw/pages/themes_page.dart';
import 'package:donkiliw/pages/home_page.dart';
import 'package:donkiliw/pages/settings_page.dart';
import 'package:donkiliw/l10n/app_localizations.dart';
import 'package:donkiliw/utils/size_x.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final PageController _pageController = PageController(
    initialPage: 0,
  );
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomePage(),
    ThemesPage(),
    CollectionsPage(),
    SettingsPage(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _currentIndex = _pageController.page?.round() ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final pageView = PageView(
      physics: const NeverScrollableScrollPhysics(),
      controller: _pageController,
      children: _pages,
    );
    final destinations = [
      (icon: Icons.home, label: l10n.home),
      (icon: Icons.category, label: l10n.themes),
      (icon: Icons.playlist_play, label: l10n.collections),
      (icon: Icons.settings, label: l10n.settings),
    ];

    // Tablets (and desktop) get a side rail, which leaves the full height
    // for content; phones keep the bottom bar.
    if (context.isTablet) {
      final colorScheme = Theme.of(context).colorScheme;
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: _pageController.jumpToPage,
              labelType: NavigationRailLabelType.all,
              groupAlignment: -0.9,
              backgroundColor: colorScheme.surface,
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    label: Text(d.label),
                  ),
              ],
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: colorScheme.outlineVariant,
            ),
            Expanded(child: pageView),
          ],
        ),
      );
    }

    return Scaffold(
      body: pageView,
      bottomNavigationBar: BottomNavigationBar(
        onTap: (index) {
          _pageController.jumpToPage(index);
        },
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        items: [
          for (final d in destinations)
            BottomNavigationBarItem(
              icon: Icon(d.icon),
              label: d.label,
            ),
        ],
      ),
    );
  }
}
