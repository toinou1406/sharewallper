
import 'package:flutter/material.dart';
import 'package:myapp/models/drawing_line.dart';
import 'package:myapp/services/firestore_service.dart';
import 'dart:math';

class DrawingProvider with ChangeNotifier {
  final String sessionId;
  final FirestoreService _firestoreService = FirestoreService();

  DrawingProvider({required this.sessionId});

  // L'ID de la ligne actuellement dessinée sur cet appareil
  String? _currentLineId;
  // La ligne actuellement dessinée sur cet appareil (pour un retour visuel immédiat)
  DrawingLine? _currentLocalLine;
  
  Color _selectedColor = Colors.black;
  double _selectedStrokeWidth = 5.0;

  // Getters
  DrawingLine? get currentLocalLine => _currentLocalLine;
  Color get selectedColor => _selectedColor;
  double get selectedStrokeWidth => _selectedStrokeWidth;

  // Stream pour écouter les lignes depuis Firestore
  Stream<List<DrawingLine>> get linesStream => _firestoreService.getLinesStream(sessionId);

  // Début d'un trait
  void startDrawing(Offset startPoint) {
    _currentLineId = _generateRandomId(); // ID stable pour toute la durée du trait
    _currentLocalLine = DrawingLine(
      points: [startPoint],
      color: _selectedColor,
      strokeWidth: _selectedStrokeWidth,
    );
    
    // Envoie le premier point à Firestore pour créer la ligne
    _firestoreService.addPoint(sessionId, _currentLineId!, startPoint, _selectedColor, _selectedStrokeWidth);
    notifyListeners();
  }

  // Pendant le trait
  void draw(Offset newPoint) {
    if (_currentLineId == null || _currentLocalLine == null) return;

    // Ajoute le point localement pour un rendu fluide
    _currentLocalLine!.points.add(newPoint);
    
    // Envoie le nouveau point à Firestore pour la synchronisation
    _firestoreService.addPoint(sessionId, _currentLineId!, newPoint, _selectedColor, _selectedStrokeWidth);
    notifyListeners();
  }

  // Fin du trait
  void endDrawing() {
    _currentLocalLine = null;
    _currentLineId = null;
    notifyListeners();
  }

  // Changements d'outils
  void changeColor(Color newColor) {
    _selectedColor = newColor;
    notifyListeners();
  }

  void changeStrokeWidth(double newWidth) {
    _selectedStrokeWidth = newWidth;
    notifyListeners();
  }
  
  // Générateur d'ID unique
  String _generateRandomId() {
    return '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(10000)}';
  }
}
