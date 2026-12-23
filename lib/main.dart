import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth/spec_auth_service.dart';
import 'navigation/spec_app.dart';
import 'theme/spec_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Attempt Firebase initialization if google-services.json / GoogleService-Info.plist
  // is present. Falls back cleanly to persistent offline/local mode if unconfigured.
  bool firebaseReady = false;
  try {
    await Firebase.initializeApp();
    firebaseReady = true;
  } catch (_) {
    firebaseReady = false;
  }

  runApp(SpecHealthApp(firebaseReady: firebaseReady));
}

class SpecHealthApp extends StatelessWidget {
  final bool firebaseReady;
  const SpecHealthApp({super.key, required this.firebaseReady});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(
          create: (_) => SpecAuthService(firebaseReady: firebaseReady),
        ),
      ],
      child: Consumer<ThemeController>(
        builder: (context, themeController, _) {
          return MaterialApp(
            title: 'SPEC_HEALTH',
            debugShowCheckedModeBanner: false,
            theme: SpecTheme.light(),
            darkTheme: SpecTheme.dark(),
            themeMode: themeController.mode.toFlutterThemeMode(),
            home: const SpecRoot(),
          );
        },
      ),
    );
  }
}
