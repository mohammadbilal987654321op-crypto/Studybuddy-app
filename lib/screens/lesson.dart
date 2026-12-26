// The lesson and quiz screens.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../content.dart';
import '../glass.dart';
import '../state.dart';

void openLesson(BuildContext context, AppState state, Topic topic) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LessonScreen(state: state, topic: topic)));
}

/// Shared frame for pages opened on top of the main screens. Escape goes back.
class SubPage extends StatelessWidget {
  const SubPage({super.key, required this.state, required this.child});
  final AppState state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).maybePop()},
      child: Focus(
        autofocus: true,
        child: Backdrop(
          red: state.red,
          child: Scaffold(appBar: AppBar(backgroundColor: Colors.transparent), body: SafeArea(child: child)),
        ),
      ),
    );
  }
}

/// Copies the details so the student can send them to whoever fixes lessons.
Future<void> reportMistake(BuildContext context, Topic t) async {
  final messenger = ScaffoldMessenger.of(context);
  await Clipboard.setData(ClipboardData(text: 'StudyBuddy 0.2.0\nLesson: ${t.id}\nTitle: ${t.title}\nWhat is wrong: '));
  messenger.showSnackBar(const SnackBar(content: Text('Details copied. Paste them into a message.')));
}

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.state, required this.topic});
  final AppState state;
  final Topic topic;
  @override
  State<LessonScreen> createState() => _LessonState();
}

class _LessonState extends State<LessonScreen> {
  bool simpler = false;
  bool another = false;
  late final notes = TextEditingController(text: widget.state.notes[widget.topic.id]);

  @override
  void dispose() {
    notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.topic;
    final s = widget.state;
    return SubPage(
      state: s,
      child: PageBody(title: t.title, children: [
        Text(t.checked ? 'Checked by a person' : 'Not yet checked by a person'),
        Glass(
          state: s,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(simpler ? t.simpler : t.explain),
            const SizedBox(height: 12),
            SelectableText(another ? t.another : t.example, style: s.course.code ? const TextStyle(fontFamily: 'monospace') : null),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              OutlinedButton(
                onPressed: () => setState(() => simpler = !simpler),
                child: Text(simpler ? 'Normal explanation' : 'Explain simpler'),
              ),
              OutlinedButton(
                onPressed: () => setState(() => another = !another),
                child: Text(another ? 'First example' : 'Another example'),
              ),
            ]),
          ]),
        ),
        Glass(state: s, child: Text('Mini task: ${t.task}')),
        Glass(
          state: s,
          child: TextField(
            controller: notes,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'My notes'),
            onChanged: (v) {
              s.notes[t.id] = v;
              s.save();
            },
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => QuizScreen(state: s, topic: t))),
          child: const Text('Answer a question'),
        ),
        TextButton(onPressed: () => reportMistake(context, t), child: const Text('Report a mistake')),
      ]),
    );
  }
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.state, required this.topic});
  final AppState state;
  final Topic topic;
  @override
  State<QuizScreen> createState() => _QuizState();
}

class _QuizState extends State<QuizScreen> {
  int? picked;
  bool hint = false;

  void pick(int i) {
    final s = widget.state;
    final id = widget.topic.id;
    setState(() => picked = i);
    s.update(() {
      if (i == widget.topic.question.answer) {
        s.done.add(id);
        s.skipped.remove(id);
      } else {
        s.mistakes.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.topic.question;
    final right = picked == q.answer;
    return SubPage(
      state: widget.state,
      child: PageBody(title: 'Quick question', children: [
        Glass(state: widget.state, child: Text(q.prompt, style: Theme.of(context).textTheme.titleLarge)),
        for (var i = 0; i < q.options.length; i++)
          OutlinedButton(onPressed: right ? null : () => pick(i), child: Text(q.options[i])),
        if (picked == null)
          TextButton(onPressed: () => setState(() => hint = true), child: const Text('Show a hint')),
        if (hint && picked == null) Text(q.hint),
        if (picked != null)
          Semantics(
            liveRegion: true,
            child: Glass(
              state: widget.state,
              child: Text(right ? 'Correct. The next step is unlocked.' : 'Not yet. ${q.again} Try again.'),
            ),
          ),
        if (right)
          FilledButton(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            child: const Text('Done'),
          ),
      ]),
    );
  }
}
