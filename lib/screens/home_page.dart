
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shared Drawing Board'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                // TODO: Implémenter la création de session
                // Pour l'instant, navigue vers une session de test
                context.go('/session/test_session');
              },
              child: const Text('Créer une nouvelle session'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // TODO: Implémenter la jonction de session
              },
              child: const Text('Rejoindre une session'),
            ),
          ],
        ),
      ),
    );
  }
}
