// Starting point: loads the lessons, then shows the app.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'content.dart';
import 'glass.dart';
import 'screens/shell.dart';
import 'state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final courses = await loadCourses(rootBundle.loadString);
  final store = await SharedPreferences.getInstance();
  final state = AppState(courses, onSave: (text) => store.setString('save', text));
  final saved = store.getString('save');
  if (saved != null && !state.restore(saved)) {
    // Keep the unreadable save aside instead of overwriting it for good.
    await store.setString('save_unreadable', saved);
  }
  runApp(StudyBuddy(state: state));
}

class StudyBuddy extends StatelessWidget {
  const StudyBuddy({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => MaterialApp(
        title: 'StudyBuddy',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light, state.red),
        darkTheme: buildTheme(Brightness.dark, state.red),
        themeMode: state.mode,
        builder: (context, child) {
          // The app's text size is applied on top of the device's setting.
          final media = MediaQuery.of(context);
          final device = media.textScaler.scale(14) / 14;
          return MediaQuery(
            data: media.copyWith(textScaler: TextScaler.linear(device * state.textSize)),
            child: child!,
          );
        },
        home: Shell(state: state),
      ),
    );
  }
}
