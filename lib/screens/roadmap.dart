import 'package:flutter/material.dart';
import '../glass.dart';
import '../state.dart';
import 'lesson.dart';
import 'subjects.dart';

class RoadmapScreen extends StatelessWidget {
  const RoadmapScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return PageBody(title: 'Roadmap', children: [
      SubjectPicker(state: state),
      for (final stage in state.course.stages)
        Glass(
          state: state,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(stage.title, style: Theme.of(context).textTheme.titleLarge),
            if (stage.topics.isEmpty) const Text('Locked. Lessons not written yet.'),
            for (final t in stage.topics)
              ListTile(
                contentPadding: EdgeInsets.zero,
                enabled: state.unlocked(t),
                leading: Icon(state.done.contains(t.id)
                    ? Icons.check_circle
                    : state.unlocked(t)
                        ? Icons.lock_open
                        : Icons.lock),
                title: Text(t.title),
                subtitle: Text(state.done.contains(t.id)
                    ? 'Done'
                    : state.skipped.contains(t.id)
                        ? 'Skipped, open any time'
                        : state.unlocked(t)
                            ? 'Open'
                            : 'Locked'),
                onTap: () => openLesson(context, state, t),
              ),
            if (stage.project != null) ...[
              const Divider(),
              Text('Project: ${stage.project}'),
              for (final item in stage.checklist)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(item),
                  value: state.ticked.contains('${state.courseId}/${stage.title}/$item'),
                  onChanged: (v) => state.update(() {
                    final key = '${state.courseId}/${stage.title}/$item';
                    v! ? state.ticked.add(key) : state.ticked.remove(key);
                  }),
                ),
            ],
          ]),
        ),
    ]);
  }
}
