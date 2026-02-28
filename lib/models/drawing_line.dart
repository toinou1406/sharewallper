
import 'dart:ui';

class DrawingLine {
  final String id;
  final List<Offset> points;
  final Color color;
  final double strokeWidth;

  DrawingLine({
    required this.id,
    required this.points,
    required this.color,
    required this.strokeWidth,
  });

  factory DrawingLine.fromMap(String id, Map<dynamic, dynamic> map) {
    final pointsData = map['points'] as Map<dynamic, dynamic>?;
    List<Offset> points = [];
    if (pointsData != null) {
        points = pointsData.values.map((pointData) {
            final pd = pointData as Map<dynamic, dynamic>;
            return Offset(pd['dx'].toDouble(), pd['dy'].toDouble());
        }).toList();
    }

    return DrawingLine(
      id: id,
      points: points,
      color: Color(map['color'] as int),
      strokeWidth: (map['strokeWidth'] as num).toDouble(),
    );
  }
}
