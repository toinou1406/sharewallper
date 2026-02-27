
import 'package:flutter/material.dart';
import 'package:myapp/models/drawing_line.dart';
import 'package:myapp/services/firestore_service.dart';
import 'dart:math';

class DrawingProvider with ChangeNotifier {
  final String sessionId;
  final FirestoreService _firestoreService = FirestoreService();

  DrawingProvider({required this.sessionId});

  String? _currentLineId;
  DrawingLine? _currentLocalLine;
  Color _selectedColor = Colors.black;
  double _selectedStrokeWidth = 5.0;

  DrawingLine? get currentLocalLine => _currentLocalLine;
  Color get selectedColor => _selectedColor;
  double get selectedStrokeWidth => _selectedStrokeWidth;

  Stream<List<DrawingLine>> get linesStream => _firestoreService.getLinesStream(sessionId);

  void startDrawing(Offset startPoint) {
    _currentLineId = _generateRandomId();
    _currentLocalLine = DrawingLine(
      points: [startPoint],
      color: _selectedColor,
      strokeWidth: _selectedStrokeWidth,
    );
    
    _firestoreService.addPoint(sessionId, _currentLineId!, startPoint, _selectedColor, _selectedStrokeWidth);
    notifyListeners();
  }

  void draw(Offset newPoint) {
    if (_currentLineId == null || _currentLocalLine == null) return;

    _currentLocalLine!.points.add(newPoint);
    _firestoreService.addPoint(sessionId, _currentLineId!, newPoint, _selectedColor, _selectedStrokeWidth);
    notifyListeners();
  }

  void endDrawing() {
    _currentLocalLine = null;
    _currentLineId = null;
    notifyListeners();
  }

  void changeColor(Color newColor) {
    _selectedColor = newColor;
    notifyListeners();
  }

  void changeStrokeWidth(double newWidth) {
    _selectedStrokeWidth = newWidth;
    notifyListeners();
  }

  // Nouvelle méthode pour effacer le canevas
  Future<void> clearCanvas() async {
    await _firestoreService.clearLines(sessionId);
    // Le StreamBuilder s'occupera de mettre à jour l'UI automatiquement
  }
  
  String _generateRandomId() {
    return '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(10000)}';
  }
}
