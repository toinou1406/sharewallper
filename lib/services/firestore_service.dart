
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:myapp/models/drawing_line.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Obtient le flux de lignes pour une session de dessin
  Stream<List<DrawingLine>> getLinesStream(String sessionId) {
    return _db
        .collection('sessions')
        .doc(sessionId)
        .collection('lines')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        final points = (data['points'] as List)
            .map((p) => Offset(p['dx'], p['dy']))
            .toList();
        return DrawingLine(
          points: points,
          color: Color(data['color']),
          strokeWidth: data['strokeWidth'],
        );
      }).toList();
    });
  }

  // Ajoute un point à la ligne actuelle ou crée une nouvelle ligne
  Future<void> addPoint(String sessionId, String lineId, Offset point, Color color, double strokeWidth) async {
    final lineRef = _db.collection('sessions').doc(sessionId).collection('lines').doc(lineId);

    // Utilise une transaction pour gérer le cas où le document n'existe pas encore
    return _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(lineRef);

      if (!snapshot.exists) {
        // La ligne n'existe pas, on la crée
        transaction.set(lineRef, {
          'points': [
            {'dx': point.dx, 'dy': point.dy}
          ],
          'color': color.value,
          'strokeWidth': strokeWidth,
        });
      } else {
        // La ligne existe, on ajoute le point
        transaction.update(lineRef, {
          'points': FieldValue.arrayUnion([
            {'dx': point.dx, 'dy': point.dy}
          ]),
        });
      }
    });
  }
}
