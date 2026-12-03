import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'services/app_state_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized() ;
  final appState = AppStateService();
  await appState.init();
  runApp(HandwrittenNotesApp(appState: appState));
}

class HandwrittenNotesApp extends StatelessWidget {
  final AppStateService appState;

  const HandwrittenNotesApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'Handwritten Notes',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.getTheme(appState.themeOption),
          home: SplashScreen(appState: appState),
        );
      },
    );
  }
}
