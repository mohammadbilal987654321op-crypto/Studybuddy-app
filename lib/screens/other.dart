// Mistakes, Progress and Settings.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../glass.dart';
import '../state.dart';
import 'lesson.dart';

class MistakesScreen extends StatelessWidget {
  const MistakesScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final list = state.topics.where((t) => state.mistakes.contains(t.id)).toList();
    return PageBody(title: 'Mistakes', children: [
      if (list.isEmpty) Glass(state: state, child: const Text('Questions to practise again will appear here.')),
      for (final t in list)
        Glass(
          state: state,
          child: ListTile(
            title: Text(t.title),
            subtitle: const Text('Practise again'),
            onTap: () => openLesson(context, state, t),
          ),
        ),
    ]);
  }
}

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return PageBody(title: 'Progress', children: [
      for (final c in state.courses)
        Glass(
          state: state,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('${c.title}: ${c.topics.where((t) => state.done.contains(t.id)).length} of ${c.topics.length}'),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: c.topics.isEmpty ? 0 : c.topics.where((t) => state.done.contains(t.id)).length / c.topics.length,
              minHeight: 10,
            ),
          ]),
        ),
      Glass(state: state, child: const Text('Streaks and badges arrive in stage 4.')),
    ]);
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return PageBody(title: 'Settings', children: [
      Glass(
        state: state,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Light or dark'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final (mode, label) in const [
              (ThemeMode.system, 'Device'),
              (ThemeMode.light, 'Light'),
              (ThemeMode.dark, 'Dark'),
            ])
              ChoiceChip(
                label: Text(label),
                selected: state.mode == mode,
                onSelected: (_) => state.update(() => state.mode = mode),
              ),
          ]),
          const SizedBox(height: 16),
          const Text('Colour'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final (red, label) in const [(false, 'Blue'), (true, 'Red')])
              ChoiceChip(
                label: Text(label),
                selected: state.red == red,
                onSelected: (_) => state.update(() => state.red = red),
              ),
          ]),
          const SizedBox(height: 16),
          Text('Text size: ${(state.textSize * 100).round()}%'),
          Slider(
            min: 0.8,
            max: 1.6,
            divisions: 8,
            value: state.textSize,
            label: '${(state.textSize * 100).round()}%',
            onChanged: (v) => state.update(() => state.textSize = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Solid panels'),
            subtitle: const Text('Easier to read and lighter on slow devices'),
            value: state.solid,
            onChanged: (v) => state.update(() => state.solid = v),
          ),
        ]),
      ),
      Glass(
        state: state,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Your progress is saved on this device only.'),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            FilledButton(onPressed: () => _export(context), child: const Text('Copy backup')),
            OutlinedButton(onPressed: () => _import(context), child: const Text('Restore backup')),
            TextButton(onPressed: () => _reset(context), child: const Text('Reset progress')),
          ]),
        ]),
      ),
    ]);
  }

  Future<void> _export(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: state.export()));
    messenger.showSnackBar(const SnackBar(content: Text('Backup copied. Paste it into a note to keep it.')));
  }

  Future<void> _import(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var text = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore backup'),
        content: TextField(
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'Paste the backup. It replaces your progress.'),
          onChanged: (v) => text = v,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Restore')),
        ],
      ),
    );
    if (ok != true) return;
    final restored = state.restore(text);
    if (restored) state.save();
    messenger.showSnackBar(SnackBar(content: Text(restored ? 'Restored.' : 'That is not a valid backup.')));
  }

  Future<void> _reset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text('This removes lessons done, mistakes and notes from this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reset')),
        ],
      ),
    );
    if (ok == true) state.reset();
  }
}
