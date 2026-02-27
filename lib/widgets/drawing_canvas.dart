
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:myapp/providers/drawing_provider.dart';
import 'package:myapp/models/drawing_line.dart';

class DrawingCanvas extends StatelessWidget {
  const DrawingCanvas({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DrawingProvider>(context);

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
      child: CustomPaint(
        painter: DrawingPainter(lines: provider.lines, currentLine: provider.currentLine),
        child: Container(), // Le canvas prendra toute la place disponible
      ),
    );
  }
}

class DrawingPainter extends CustomPainter {
  final List<DrawingLine> lines;
  final DrawingLine? currentLine;

  DrawingPainter({required this.lines, this.currentLine});

  @override
  void paint(Canvas canvas, Size size) {
    // Dessine toutes les lignes terminées
    for (final line in lines) {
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

    // Dessine la ligne en cours
    if (currentLine != null && currentLine!.points.length > 1) {
       final paint = Paint()
        ..color = currentLine!.color
        ..strokeWidth = currentLine!.strokeWidth
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
        
      final path = Path()..moveTo(currentLine!.points.first.dx, currentLine!.points.first.dy);
      for (var i = 1; i < currentLine!.points.length; i++) {
        path.lineTo(currentLine!.points[i].dx, currentLine!.points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true; // Pour l'instant, on redessine toujours. On peut optimiser plus tard.
  }
}

