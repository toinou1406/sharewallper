
import 'package:flutter/material.dart';

class DrawingPage extends StatelessWidget {
  final String sessionId;

  const DrawingPage({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Session: $sessionId'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // TODO: Ajouter une boîte de dialogue de confirmation
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Center(
        child: Text('Le dessin se passera ici pour la session $sessionId'),
      ),
    );
  }
}
