// Everything the app remembers, and how it is saved and restored.
import 'dart:convert';
import 'package:flutter/material.dart';
import 'content.dart';

class AppState extends ChangeNotifier {
  AppState(this.courses, {this.onSave}) : courseId = courses.first.id;
  final List<Course> courses;

  /// Called with the backup text after every change.
  final void Function(String)? onSave;

  String courseId;
  ThemeMode mode = ThemeMode.system;
  bool red = false;
  bool solid = false;
  double textSize = 1.0;

  final done = <String>{};
  final skipped = <String>{};
  final mistakes = <String>{};
  final notes = <String, String>{};
  final ticked = <String>{};

  Course get course => courses.firstWhere((c) => c.id == courseId);
  List<Topic> get topics => [for (final c in courses) ...c.topics];

  /// The first topic of this subject that is neither finished nor skipped.
  Topic? get today {
    for (final t in course.topics) {
      if (!done.contains(t.id) && !skipped.contains(t.id)) return t;
    }
    return null;
  }

  bool unlocked(Topic t) => done.contains(t.id) || skipped.contains(t.id) || t == today;

  /// Change something, save it, then redraw the screens.
  void update(VoidCallback change) {
    change();
    save();
    notifyListeners();
  }

  void save() => onSave?.call(export());

  String export() => jsonEncode({
        'version': 1,
        'course': courseId,
        'mode': mode.name,
        'red': red,
        'solid': solid,
        'textSize': textSize,
        'done': done.toList(),
        'skipped': skipped.toList(),
        'mistakes': mistakes.toList(),
        'notes': notes,
        'ticked': ticked.toList(),
      });

  /// Restores a backup. Returns false, changing nothing, if the text is not valid.
  bool restore(String source) {
    if (source.length > 500000) return false;
    try {
      final j = jsonDecode(source) as Map<String, dynamic>;
      if (j['version'] != 1) return false;
      // Read everything first, so a bad file cannot leave half a restore.
      Set<String> list(String key) => Set<String>.from(List<String>.from(j[key] as List));
      final newDone = list('done');
      final newSkipped = list('skipped');
      final newMistakes = list('mistakes');
      final newTicked = list('ticked');
      final newNotes = Map<String, String>.from(j['notes'] as Map);
      final newCourse = j['course'] as String;
      final newMode = ThemeMode.values.byName(j['mode'] as String);
      final newRed = j['red'] as bool;
      final newSolid = j['solid'] as bool;
      final newSize = (j['textSize'] as num).toDouble().clamp(0.8, 1.6).toDouble();

      courseId = courses.any((c) => c.id == newCourse) ? newCourse : courses.first.id;
      mode = newMode;
      red = newRed;
      solid = newSolid;
      textSize = newSize;
      done..clear()..addAll(newDone);
      skipped..clear()..addAll(newSkipped);
      mistakes..clear()..addAll(newMistakes);
      ticked..clear()..addAll(newTicked);
      notes..clear()..addAll(newNotes);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  void reset() => update(() {
        done.clear();
        skipped.clear();
        mistakes.clear();
        notes.clear();
        ticked.clear();
      });
}
