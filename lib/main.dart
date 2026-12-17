import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/practice_backend.dart';
import 'screens/splash_screen.dart';
import 'state/practice_store.dart';
import 'theme/app_theme.dart';
import 'widgets/phone_frame.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const PracticeApp());
}

/// The dentist's practice app. Owns the in-memory store.
class PracticeApp extends StatefulWidget {
  const PracticeApp({
    super.key,
    this.clock,
    this.themeMode,
    this.backend,
  });

  /// Overrides "now"; used by tests.
  final DateTime Function()? clock;

  /// Overrides the starting theme; used by tests and screenshots.
  final ThemeMode? themeMode;

  /// Overrides the backend; used by tests.
  final PracticeBackend? backend;

  @override
  State<PracticeApp> createState() => _PracticeAppState();
}

class _PracticeAppState extends State<PracticeApp> {
  late final PracticeStore _store = PracticeStore(
    clock: widget.clock,
    backend: widget.backend,
  )..setThemeMode(widget.themeMode ?? ThemeMode.system);

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PracticeScope(
      notifier: _store,
      child: ListenableBuilder(
        listenable: _store,
        builder: (context, _) => MaterialApp(
          title: _store.appDisplayName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _store.themeMode,
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: Colors.transparent,
            ),
            child: PhoneFrame(child: child!),
          ),
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
