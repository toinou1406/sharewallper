
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:myapp/providers/drawing_provider.dart';
import 'package:myapp/models/drawing_line.dart';

class DrawingCanvas extends StatelessWidget {
  const DrawingCanvas({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DrawingProvider>(context, listen: false);

    return StreamBuilder<List<DrawingLine>>(
      stream: provider.linesStream, // On écoute le flux de Firestore
      builder: (context, snapshot) {
        
        // Gestion des états du stream
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}'));
        }

        final firestoreLines = snapshot.data ?? [];

        return GestureDetector(
          onPanStart: (details) {
            provider.startDrawing(details.localPosition);
          },
          onPanUpdate: (details) {
            provider.draw(details.localPosition);
          },
          onPanEnd: (details) {
            provider.endDrawing();
          },
          child: Consumer<DrawingProvider>(
            builder: (context, localProvider, child) {
              return CustomPaint(
                // On passe les lignes de Firestore ET la ligne locale au Painter
                painter: DrawingPainter(
                  firestoreLines: firestoreLines,
                  localLine: localProvider.currentLocalLine,
                ),
                child: Container(),
              );
            },
          ),
        );
      },
    );
  }
}

class DrawingPainter extends CustomPainter {
  final List<DrawingLine> firestoreLines; // Lignes venant de la base de données
  final DrawingLine? localLine;       // Ligne en cours de dessin sur l'appareil

  DrawingPainter({required this.firestoreLines, this.localLine});

  @override
  void paint(Canvas canvas, Size size) {
    // Dessine toutes les lignes de Firestore
    for (final line in firestoreLines) {
      _paintLine(canvas, line);
    }

    // Dessine la ligne locale en cours (pour un retour immédiat)
    if (localLine != null) {
      _paintLine(canvas, localLine!);
    }
  }

  void _paintLine(Canvas canvas, DrawingLine line) {
    final paint = Paint()
      ..color = line.color
      ..strokeWidth = line.strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (line.points.length > 1) {
      final path = Path()..moveTo(line.points.first.dx, line.points.first.dy);
      for (var i = 1; i < line.points.length; i++) {
        path.lineTo(line.points[i].dx, line.points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant DrawingPainter oldDelegate) {
    // Redessine si les lignes de firestore OU la ligne locale ont changé
    return oldDelegate.firestoreLines != firestoreLines || oldDelegate.localLine != localLine;
  }
}
