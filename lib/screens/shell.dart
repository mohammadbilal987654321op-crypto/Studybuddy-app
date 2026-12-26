// Navigation: a bottom bar on phones, a side rail on wide screens.
// Keyboard: Tab moves, Enter activates, Ctrl+1 to Ctrl+5 change screen.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../glass.dart';
import '../state.dart';
import 'home.dart';
import 'other.dart';
import 'roadmap.dart';

class Shell extends StatefulWidget {
  const Shell({super.key, required this.state});
  final AppState state;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;

  static const items = [
    (Icons.home_outlined, 'Home'),
    (Icons.route_outlined, 'Roadmap'),
    (Icons.book_outlined, 'Mistakes'),
    (Icons.insights_outlined, 'Progress'),
    (Icons.settings_outlined, 'Settings'),
  ];
  static const keys = [
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
  ];

  void go(int i) => setState(() => index = i);

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final page = switch (index) {
      0 => HomeScreen(state: s),
      1 => RoadmapScreen(state: s),
      2 => MistakesScreen(state: s),
      3 => ProgressScreen(state: s),
      _ => SettingsScreen(state: s),
    };
    final still = MediaQuery.of(context).disableAnimations;
    final body = AnimatedSwitcher(
      duration: Duration(milliseconds: still ? 0 : 200),
      child: KeyedSubtree(key: ValueKey(index), child: page),
    );
    final wide = MediaQuery.of(context).size.width >= 800;

    return CallbackShortcuts(
      bindings: {
        for (var i = 0; i < keys.length; i++) SingleActivator(keys[i], control: true): () => go(i),
      },
      child: Focus(
        autofocus: true,
        child: Backdrop(
          red: s.red,
          child: Scaffold(
            body: SafeArea(
              child: wide
                  ? Row(children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Glass(
                          state: s,
                          padding: const EdgeInsets.all(8),
                          child: LayoutBuilder(
                            builder: (context, box) => SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(minHeight: box.maxHeight),
                                child: IntrinsicHeight(
                                  child: NavigationRail(
                                    backgroundColor: Colors.transparent,
                                    labelType: NavigationRailLabelType.all,
                                    selectedIndex: index,
                                    onDestinationSelected: go,
                                    destinations: [
                                      for (final (icon, label) in items)
                                        NavigationRailDestination(icon: Icon(icon), label: Text(label)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(child: body),
                    ])
                  : body,
            ),
            bottomNavigationBar: wide
                ? null
                : NavigationBar(
                    selectedIndex: index,
                    onDestinationSelected: go,
                    destinations: [
                      for (final (icon, label) in items) NavigationDestination(icon: Icon(icon), label: label),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
