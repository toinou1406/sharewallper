
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';

import 'package:myapp/screens/home_page.dart';
import 'package:myapp/screens/drawing_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Lit l'ID de session sauvegardé AVANT de lancer l'app
  final prefs = await SharedPreferences.getInstance();
  final String? savedSessionId = prefs.getString('current_session_id');

  runApp(MyApp(savedSessionId: savedSessionId));
}

class MyApp extends StatelessWidget {
  final String? savedSessionId;
  late final GoRouter _router;

  MyApp({super.key, this.savedSessionId}) {
    _router = GoRouter(
      // La route initiale dépend de si une session est sauvegardée ou non
      initialLocation: savedSessionId != null ? '/session/$savedSessionId' : '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) {
            return const HomePage();
          },
          routes: <RouteBase>[
            GoRoute(
              path: 'session/:sessionId',
              builder: (BuildContext context, GoRouterState state) {
                final String sessionId = state.pathParameters['sessionId']!;
                return DrawingPage(sessionId: sessionId);
              },
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      title: 'Shared Drawing Board',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
    );
  }
}
