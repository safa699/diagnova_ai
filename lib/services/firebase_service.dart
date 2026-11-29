
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get currently logged-in user
  String? get currentUserId => _auth.currentUser?.uid;

  // Save chatbot conversation
  Future<void> saveChatMessage({
    required String userMessage,
    required String botResponse,
  }) async {
    final userId = currentUserId;

    if (userId == null) {
      throw Exception('Please login first.');
    }

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('chat_history')
        .add({
      'userMessage': userMessage,
      'botResponse': botResponse,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Get chatbot history
  Stream<QuerySnapshot<Map<String, dynamic>>> getChatHistory() {
    final userId = currentUserId;

    if (userId == null) {
      throw Exception('Please login first.');
    }

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('chat_history')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // Save symptom prediction
  Future<void> savePrediction({
    required List<String> symptoms,
    required String predictedCondition,
    double? confidence,
  }) async {
    final userId = currentUserId;

    if (userId == null) {
      throw Exception('Please login first.');
    }

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('prediction_history')
        .add({
      'symptoms': symptoms,
      'predictedCondition': predictedCondition,
      'confidence': confidence,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Get symptom prediction history
  Stream<QuerySnapshot<Map<String, dynamic>>>
  getPredictionHistory() {
    final userId = currentUserId;

    if (userId == null) {
      throw Exception('Please login first.');
    }

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('prediction_history')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}
