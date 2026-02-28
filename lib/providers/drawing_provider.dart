
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:myapp/models/drawing_line.dart';

class DrawingProvider with ChangeNotifier {
  final String sessionId;
  late final DatabaseReference _sessionRef;
  late final DatabaseReference _linesRef;
  StreamSubscription<DatabaseEvent>? _linesSubscription;

  List<DrawingLine> _lines = [];
  DrawingLine? _currentLine;
  Color _selectedColor = Colors.black;
  double _selectedStrokeWidth = 5.0;

  DrawingProvider({required this.sessionId}) {
    _sessionRef = FirebaseDatabase.instance.ref('sessions/$sessionId');
    _linesRef = _sessionRef.child('lines');
    _listenToLines();
  }

  List<DrawingLine> get lines => _lines;
  Color get selectedColor => _selectedColor;
  double get selectedStrokeWidth => _selectedStrokeWidth;

  void _listenToLines() {
    _linesSubscription = _linesRef.onValue.listen((DatabaseEvent event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
          _lines = [];
          notifyListeners();
          return;
      }
      final newLines = data.entries.map((entry) {
          final lineId = entry.key;
          final lineData = entry.value as Map<dynamic, dynamic>;
          return DrawingLine.fromMap(lineId, lineData);
      }).toList();

      _lines = newLines;
      notifyListeners();
    });
  }

  void startDrawing(Offset startPoint) {
    final lineId = _linesRef.push().key; // Generate a unique ID for the line.
    if (lineId == null) return;

    _currentLine = DrawingLine(
      id: lineId,
      points: [startPoint],
      color: _selectedColor,
      strokeWidth: _selectedStrokeWidth,
    );
    
    // Create the line object in Firebase
    _linesRef.child(lineId).set({
        // ignore: deprecated_member_use
        'color': _selectedColor.value,
        'strokeWidth': _selectedStrokeWidth,
        'points': { 
            '0': {'dx': startPoint.dx, 'dy': startPoint.dy}
        }
    });

    _lines.add(_currentLine!);
    notifyListeners();
  }

  void draw(Offset newPoint) {
    if (_currentLine == null) return;

    _currentLine!.points.add(newPoint);
    // Add the new point to the existing line in Firebase.
    _linesRef.child(_currentLine!.id).child('points').push().set({
        'dx': newPoint.dx,
        'dy': newPoint.dy
    });
    notifyListeners();
  }

  void endDrawing() {
    _currentLine = null;
  }

  void changeColor(Color newColor) {
    _selectedColor = newColor;
    notifyListeners();
  }

  void changeStrokeWidth(double newWidth) {
    _selectedStrokeWidth = newWidth;
    notifyListeners();
  }

  Future<void> clearCanvas() async {
    // Remove all lines for this session from Firebase.
    await _linesRef.remove();
    // The listener will automatically clear the local list.
  }

  @override
  void dispose() {
    _linesSubscription?.cancel();
    super.dispose();
  }
}
