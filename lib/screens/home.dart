import 'package:flutter/material.dart';
import '../glass.dart';
import '../state.dart';
import 'lesson.dart';
import 'subjects.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final t = state.today;
    final text = Theme.of(context).textTheme;
    return PageBody(title: 'Today', children: [
      SubjectPicker(state: state),
      Glass(
        state: state,
        child: t == null
            ? const Text('You have reached the end of this subject\'s lessons. Nice work.')
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('About ${t.minutes} minutes'),
                const SizedBox(height: 8),
                Text(t.title, style: text.headlineSmall),
                const SizedBox(height: 8),
                Text(t.explain),
                const SizedBox(height: 16),
                FilledButton(onPressed: () => openLesson(context, state, t), child: const Text('Start lesson')),
                TextButton(
                  onPressed: () => state.update(() => state.skipped.add(t.id)),
                  child: const Text('Skip for today'),
                ),
              ]),
      ),
      Glass(
        state: state,
        child: Text(state.done.isEmpty
            ? 'Revision will appear here after your first lesson.'
            : 'Finished so far: ${state.done.length}. Timed revision arrives in stage 4.'),
      ),
    ]);
  }
}
