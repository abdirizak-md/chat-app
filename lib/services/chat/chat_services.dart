import 'package:chat_app/models/message.dart';
import 'package:chat_app/services/auth/auth_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatServices {
  // get the firestore instance
  final FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  final authService = AuthServices();

  // get user stream
  Stream<List<Map<String, dynamic>>> getUserStream() {
    return firebaseFirestore.collection("Users").snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        // go through each individual user
        final user = doc.data();

        // then return the user
        return user;
      }).toList();
    });
  }

  // send message
  Future<void> sendMessage(String receiverID, message) async {
    // get current user info
    final String currentUserID = authService.user!.uid;
    final String currentEmail = authService.user!.email!;
    final DateTime _timestamp = DateTime.now();

    // create a new message
    Message newMessage = Message(
      senderID: currentUserID,
      senderEmail: currentEmail,
      receiverID: receiverID,
      message: message,
      timestamp: _timestamp,
    );

    // construct chat room id for the two users ( sorted to ensure the uniqueness)
    List<String> ids = [currentUserID, receiverID];
    ids.sort(); // sort the ids (this ensures the chatRoomsID is the same for any two people
    String chatRoomId = ids.join("_");

    // then add new message to database
    await firebaseFirestore
        .collection("chat-rooms")
        .doc(chatRoomId)
        .collection("message")
        .add(newMessage.toMap());
  }

  // get message
  Stream<QuerySnapshot> getMessages(String userId, otherUserId) {
    // construct a chatRoom id for the two users
    List<String> ids = [userId, otherUserId];
    ids.sort();
    String chatRooms = ids.join("_");

    return firebaseFirestore
        .collection("chat-rooms")
        .doc(chatRooms)
        .collection("message")
        .orderBy("timestamp", descending: false)
        .snapshots();
  }
}
