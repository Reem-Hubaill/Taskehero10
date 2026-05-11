import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taskhero/services/session.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // CREATE CHAT ID
  String getChatId(String parentId, String childId) {
    return parentId.compareTo(childId) > 0
        ? parentId + childId
        : childId + parentId;
  }

  // SEND MESSAGE
  Future<void> sendMessage({
    required String receiverId,
    required String message,
  }) async {
    final senderId = AppSession.userId;

    if (senderId == null) return;

    String parentId = AppSession.userRole == "parent"
        ? senderId
        : AppSession.parentId!;

    String childId = AppSession.userRole == "child" ? senderId : receiverId;

    String chatId = getChatId(parentId, childId);

    await _firestore
        .collection("chats")
        .doc(chatId)
        .collection("messages")
        .add({
          "senderId": senderId,
          "receiverId": receiverId,
          "message": message,
          "timestamp": FieldValue.serverTimestamp(),
          'isRead': false,
        });
  }

  // GET MESSAGES
  Stream<QuerySnapshot> getMessages(String parentId, String childId) {
    String chatId = getChatId(parentId, childId);

    return _firestore
        .collection("chats")
        .doc(chatId)
        .collection("messages")
        .orderBy("timestamp", descending: false)
        .snapshots();
  }
}
