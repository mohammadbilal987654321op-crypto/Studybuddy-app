import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/content.dart';
import 'package:studybuddy/main.dart';
import 'package:studybuddy/state.dart';

late List<Course> courses;
AppState load() => AppState(courses);

void main() {
  setUpAll(() async {
    courses = await loadCourses((path) async => File(path).readAsStringSync());
  });

  test('a backup restores, and a broken one changes nothing', () {
    final a = load()
      ..done.add('py-print')
      ..notes['py-print'] = 'my note';
    final b = load();
    expect(b.restore(a.export()), isTrue);
    expect(b.done, contains('py-print'));
    expect(b.notes['py-print'], 'my note');
    for (final bad in ['', 'hello', '[]', '{"version":1,"done":[1]}']) {
      expect(b.restore(bad), isFalse, reason: bad);
    }
    expect(b.done, contains('py-print'));
  });

  for (final (name, size) in const [('phone', Size(360, 640)), ('desktop', Size(1280, 800))]) {
    testWidgets('$name: every screen opens with large text', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final state = load()..textSize = 1.6;
      await tester.pumpWidget(StudyBuddy(state: state));
      for (final label in ['Roadmap', 'Mistakes', 'Progress', 'Settings', 'Home']) {
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: label);
      }
    });
  }

  testWidgets('wrong answer explains again, right answer unlocks', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = load();
    await tester.pumpWidget(StudyBuddy(state: state));
    await tester.tap(find.text('Start lesson'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Answer a question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('print'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not yet'), findsOneWidget);
    await tester.tap(find.text('Hi'));
    await tester.pumpAndSettle();
    expect(state.done, contains('py-print'));
    expect(state.today!.id, 'py-variables');
  });
}
