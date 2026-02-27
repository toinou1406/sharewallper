
import 'package:flutter/material.dart';

class DrawingLine {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;

  DrawingLine({
    required this.points,
    required this.color,
    required this.strokeWidth,
  });
}
