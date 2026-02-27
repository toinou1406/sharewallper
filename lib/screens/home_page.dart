
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dart:math'; // Pour générer un ID de session

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Génère un ID de session simple et aléatoire
  String _generateSessionId() {
    final random = Random();
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return String.fromCharCodes(Iterable.generate(
        6, (_) => chars.codeUnitAt(random.nextInt(chars.length))));
  }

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
                final sessionId = _generateSessionId();
                context.go('/session/$sessionId');
              },
              child: const Text('Créer une nouvelle session'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _showJoinSessionDialog(context),
              child: const Text('Rejoindre une session'),
            ),
          ],
        ),
      ),
    );
  }

  // Affiche la boîte de dialogue pour rejoindre une session
  void _showJoinSessionDialog(BuildContext context) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Rejoindre une session'),
          content: TextField(
            controller: textController,
            decoration: const InputDecoration(
              hintText: "Entrez l'ID de la session",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                final sessionId = textController.text.trim();
                if (sessionId.isNotEmpty) {
                  Navigator.of(context).pop();
                  context.go('/session/$sessionId');
                }
              },
              child: const Text('Rejoindre'),
            ),
          ],
        );
      },
    );
  }
}
