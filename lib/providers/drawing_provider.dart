
import 'package:flutter/material.dart';
import 'package:myapp/models/drawing_line.dart';
import 'package:myapp/services/firestore_service.dart';
import 'dart:math'; // Pour générer un ID de ligne aléatoire

class DrawingProvider with ChangeNotifier {
  final String sessionId;
  final FirestoreService _firestoreService = FirestoreService();

  DrawingProvider({required this.sessionId}) {
    // On pourrait initialiser des choses ici si nécessaire
  }

  List<DrawingLine> _lines = [];
  DrawingLine? _currentLine;
  Color _selectedColor = Colors.black;
  double _selectedStrokeWidth = 5.0;

  // Getters pour accéder à l'état depuis l'extérieur
  List<DrawingLine> get lines => _lines;
  DrawingLine? get currentLine => _currentLine;
  Color get selectedColor => _selectedColor;
  double get selectedStrokeWidth => _selectedStrokeWidth;

  // Stream pour écouter les lignes depuis Firestore
  Stream<List<DrawingLine>> get linesStream => _firestoreService.getLinesStream(sessionId);

  // Méthode appelée au début d'un nouveau trait
  void startDrawing(Offset startPoint) {
    final lineId = _generateRandomId(); // Génère un ID unique pour la nouvelle ligne
    _currentLine = DrawingLine(
      points: [startPoint],
      color: _selectedColor,
      strokeWidth: _selectedStrokeWidth,
    );
    // Envoie immédiatement le premier point à Firestore
    _firestoreService.addPoint(sessionId, lineId, startPoint, _selectedColor, _selectedStrokeWidth);
    notifyListeners();
  }

  // Méthode appelée pendant le dessin
  void draw(Offset newPoint) {
    if (_currentLine == null) return;

    _currentLine!.points.add(newPoint);
    // Envoie le nouveau point à Firestore
    _firestoreService.addPoint(sessionId, _currentLineId, newPoint, _selectedColor, _selectedStrokeWidth);
    notifyListeners();
  }

  // Méthode appelée à la fin d'un trait
  void endDrawing() {
    _lines.add(_currentLine!);
    _currentLine = null;
    notifyListeners();
  }

  // Méthodes pour changer la couleur et l'épaisseur
  void changeColor(Color newColor) {
    _selectedColor = newColor;
    notifyListeners();
  }

  void changeStrokeWidth(double newWidth) {
    _selectedStrokeWidth = newWidth;
    notifyListeners();
  }
  
  // Helper pour générer un ID de ligne (simpliste mais suffisant pour commencer)
  String _generateRandomId() {
    return DateTime.now().millisecondsSinceEpoch.toString() + '_' + Random().nextInt(10000).toString();
  }
  
  // On a besoin de l'ID de la ligne actuelle pour la mise à jour
  String get _currentLineId {
     if (_currentLine == null) {
       return _generateRandomId();
     }
     // Pour cet exemple, nous allons utiliser le timestamp de début comme ID.
     // Dans une app réelle, on utiliserait un vrai UUID.
     final point = _currentLine!.points.first;
     return '${point.dx}_${point.dy}'.replaceAll('.', '_');
  }

}
