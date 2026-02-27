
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
      if (snapshot.docs.isEmpty) return [];
      return snapshot.docs.map((doc) => DrawingLine.fromFirestore(doc)).toList();
    });
  }

  // Ajoute un point à une ligne. Crée la ligne si elle n'existe pas.
  Future<void> addPoint(String sessionId, String lineId, Offset point, Color color, double strokeWidth) async {
    final lineRef = _db.collection('sessions').doc(sessionId).collection('lines').doc(lineId);
    
    final data = {
      // Utilise FieldValue.arrayUnion pour ajouter un point sans conflit
      'points': FieldValue.arrayUnion([{'dx': point.dx, 'dy': point.dy}]),
      // Ces valeurs ne sont définies que lors du premier ajout de point
      'color': color.value,
      'strokeWidth': strokeWidth,
    };

    // SetOptions(merge: true) crée le document s'il n'existe pas,
    // ou fusionne les données s'il existe. Parfait pour notre cas.
    return lineRef.set(data, SetOptions(merge: true));
  }

  // Supprime toutes les lignes d'une session
  Future<void> clearLines(String sessionId) async {
    final linesCollection = _db.collection('sessions').doc(sessionId).collection('lines');
    final snapshot = await linesCollection.get();

    if (snapshot.docs.isEmpty) {
      return; // Rien à supprimer
    }

    // Utilise un WriteBatch pour supprimer tous les documents en une seule opération atomique
    final batch = _db.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }

    return batch.commit();
  }
}
