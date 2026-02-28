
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
        painter: DrawingPainter(lines: provider.lines),
        child: Container(),
      ),
    );
  }
}

class DrawingPainter extends CustomPainter {
  final List<DrawingLine> lines;

  DrawingPainter({required this.lines});

  @override
  void paint(Canvas canvas, Size size) {
    for (final line in lines) {
      _paintLine(canvas, line);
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
    return oldDelegate.lines != lines;
  }
}
