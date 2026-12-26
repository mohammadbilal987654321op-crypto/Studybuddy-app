// Buttons to choose which subject to study.
import 'package:flutter/material.dart';
import '../state.dart';

class SubjectPicker extends StatelessWidget {
  const SubjectPicker({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 8, runSpacing: 8, children: [
      for (final c in state.courses)
        ChoiceChip(
          label: Text(c.title),
          selected: c.id == state.courseId,
          onSelected: (_) => state.update(() => state.courseId = c.id),
        ),
    ]);
  }
}
