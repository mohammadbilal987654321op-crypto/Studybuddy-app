// Turns the lesson JSON file into Dart objects the screens can use.
import 'dart:convert';

class Question {
  Question(Map<String, dynamic> j)
      : prompt = j['prompt'] as String,
        options = List<String>.from(j['options'] as List),
        answer = j['answer'] as int,
        hint = j['hint'] as String,
        again = j['again'] as String;
  final String prompt, hint, again;
  final List<String> options;
  final int answer;
}

class Topic {
  Topic(Map<String, dynamic> j)
      : id = j['id'] as String,
        title = j['title'] as String,
        minutes = j['minutes'] as int,
        checked = j['checked'] as bool,
        explain = j['explain'] as String,
        simpler = j['simpler'] as String,
        example = j['example'] as String,
        another = j['another'] as String,
        task = j['task'] as String,
        question = Question(j['question'] as Map<String, dynamic>);
  final String id, title, explain, simpler, example, another, task;
  final int minutes;
  final bool checked;
  final Question question;
}

class Stage {
  Stage(Map<String, dynamic> j)
      : title = j['title'] as String,
        topics = [for (final t in j['topics'] as List) Topic(t as Map<String, dynamic>)],
        project = (j['project'] as Map?)?['title'] as String?,
        checklist = List<String>.from((j['project'] as Map?)?['checklist'] as List? ?? const []);
  final String title;
  final List<Topic> topics;
  final String? project;
  final List<String> checklist;
}

class Course {
  Course(Map<String, dynamic> j)
      : id = j['id'] as String,
        title = j['title'] as String,
        code = j['code'] as bool? ?? false,
        stages = [for (final s in j['stages'] as List) Stage(s as Map<String, dynamic>)];
  final String id, title;
  final bool code;
  final List<Stage> stages;
  List<Topic> get topics => [for (final s in stages) ...s.topics];
}

/// Reads index.json, then one file for each subject listed in it.
Future<List<Course>> loadCourses(Future<String> Function(String path) read) async {
  final names = List<String>.from(jsonDecode(await read('assets/content/index.json')) as List);
  return [
    for (final n in names) Course(jsonDecode(await read('assets/content/$n.json')) as Map<String, dynamic>),
  ];
}
