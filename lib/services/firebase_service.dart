
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Currently logged-in user
  String? get currentUserId => _auth.currentUser?.uid;

  // User conversations collection
  CollectionReference<Map<String, dynamic>>
  get _conversations {
    final userId = currentUserId;

    if (userId == null) {
      throw Exception('Please login first.');
    }

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('chat_conversations');
  }

  // =====================================================
  // CREATE NEW CHAT
  // =====================================================

  Future<String> createNewChat({
    required String title,
  }) async {
    final doc = await _conversations.add({
      'title': title,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'lastMessage': '',
    });

    return doc.id;
  }

  // =====================================================
  // GET ALL CONVERSATIONS
  // =====================================================

  Stream<QuerySnapshot<Map<String, dynamic>>>
  getConversations() {
    return _conversations
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

  // =====================================================
  // SAVE MESSAGE IN A CONVERSATION
  // =====================================================

  Future<void> saveChatMessage({
    required String conversationId,
    required String userMessage,
    required String botResponse,
  }) async {
    final conversationRef =
    _conversations.doc(conversationId);

    final messageRef =
    conversationRef.collection('messages');

    final batch = _firestore.batch();

    final newMessage = messageRef.doc();

    batch.set(newMessage, {
      'userMessage': userMessage,
      'botResponse': botResponse,
      'timestamp': FieldValue.serverTimestamp(),
    });

    batch.update(conversationRef, {
      'lastMessage': userMessage,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  // =====================================================
  // GET MESSAGES OF SELECTED CONVERSATION
  // =====================================================

  Stream<QuerySnapshot<Map<String, dynamic>>>
  getConversationMessages(String conversationId) {
    return _conversations
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp')
        .snapshots();
  }

  // =====================================================
  // DELETE CONVERSATION
  // =====================================================

  Future<void> deleteConversation(
      String conversationId) async {
    final conversationRef =
    _conversations.doc(conversationId);

    final messages = await conversationRef
        .collection('messages')
        .get();

    final batch = _firestore.batch();

    for (final message in messages.docs) {
      batch.delete(message.reference);
    }

    batch.delete(conversationRef);

    await batch.commit();
  }

  // =====================================================
  // OLD CHAT HISTORY - PRESERVED
  // =====================================================

  Future<void> saveLegacyChatMessage({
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

  Stream<QuerySnapshot<Map<String, dynamic>>>
  getChatHistory() {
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

  // =====================================================
  // SAVE SYMPTOM PREDICTION
  // =====================================================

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

  // =====================================================
  // GET SYMPTOM PREDICTION HISTORY
  // =====================================================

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
