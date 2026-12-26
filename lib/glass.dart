// The "liquid glass" look: colourful background plus frosted panels.
import 'dart:ui';
import 'package:flutter/material.dart';
import 'state.dart';

ThemeData buildTheme(Brightness brightness, bool red) {
  final dark = brightness == Brightness.dark;
  final accent = red
      ? (dark ? const Color(0xFFFFC3C3) : const Color(0xFFB3212F))
      : (dark ? const Color(0xFFC3CAFF) : const Color(0xFF2F3FC4));
  final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: brightness).copyWith(
    primary: accent,
    onPrimary: dark ? (red ? const Color(0xFF3A1014) : const Color(0xFF12153A)) : Colors.white,
  );
  return ThemeData(colorScheme: scheme, useMaterial3: true, scaffoldBackgroundColor: Colors.transparent);
}

class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.red, required this.child});
  final bool red;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark
        ? (red ? const Color(0xFF1C080C) : const Color(0xFF0D0F22))
        : (red ? const Color(0xFFFFF0F0) : const Color(0xFFEEF1FB));
    final blobs = red
        ? (dark
            ? const [Color(0xFF8F1D2C), Color(0xFFA3362A), Color(0xFF7A1F45)]
            : const [Color(0xFFFFB3B3), Color(0xFFFFC9A8), Color(0xFFFFC1DA)])
        : (dark
            ? const [Color(0xFF1D5F8F), Color(0xFF55348F), Color(0xFF7A2D55)]
            : const [Color(0xFF9FD8FF), Color(0xFFD5B8FF), Color(0xFFFFC9DC)]);
    const spots = [Alignment(-0.9, -0.8), Alignment(0.9, -0.3), Alignment(-0.3, 0.9)];
    return ColoredBox(
      color: base,
      child: Stack(fit: StackFit.expand, children: [
        for (var i = 0; i < 3; i++)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(center: spots[i], radius: 0.8, colors: [blobs[i], blobs[i].withValues(alpha: 0)]),
            ),
          ),
        child,
      ]),
    );
  }
}

class Glass extends StatelessWidget {
  const Glass({super.key, required this.state, required this.child, this.padding = const EdgeInsets.all(20)});
  final AppState state;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // High-contrast system setting also switches to solid panels.
    final solid = state.solid || MediaQuery.of(context).highContrast;
    final tint = dark
        ? (state.red ? const Color(0xFF421820) : const Color(0xFF1E2242))
        : Colors.white;
    final radius = BorderRadius.circular(28);
    final panel = Material(
      color: tint.withValues(alpha: solid ? 1 : 0.6),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: Colors.white.withValues(alpha: dark ? 0.2 : 0.85)),
      ),
      child: Padding(padding: padding, child: child),
    );
    // Blur is costly on weak phones, so solid mode skips it.
    if (solid) return panel;
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24), child: panel),
    );
  }
}

/// A scrolling column that stays readable on wide screens.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Semantics(header: true, child: Text(title, style: Theme.of(context).textTheme.headlineMedium)),
          const SizedBox(height: 16),
          for (final c in children) Padding(padding: const EdgeInsets.only(bottom: 16), child: c),
        ]),
      ),
    );
  }
}
