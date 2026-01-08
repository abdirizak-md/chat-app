import 'package:chat_app/components/chat_bubble.dart';
import 'package:chat_app/components/my_text_field.dart';
import 'package:chat_app/pages/settings_page.dart';
import 'package:chat_app/services/auth/auth_services.dart';
import 'package:chat_app/services/chat/chat_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ChatMessage extends StatefulWidget {
  final String receivedEmail;
  final String receiverID;
  const ChatMessage({
    super.key,
    required this.receivedEmail,
    required this.receiverID,
  });

  @override
  State<ChatMessage> createState() => _ChatMessageState();
}

class _ChatMessageState extends State<ChatMessage> {
  // get text controller access to get what user has typed
  final textController = TextEditingController();

  // auth and chat services
  final authService = AuthServices();

  final chatService = ChatServices();

  // send a message
  void sendMessage() async {
    // if there something in the text field
    if (textController.text.isNotEmpty) {
      await chatService.sendMessage(widget.receiverID, textController.text);
    }

    // clear the controller
    textController.clear();

    scrollDown();
  }

  // for text field focus
  FocusNode myFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    // add listener to focus node
    myFocusNode.addListener(() {
      if (myFocusNode.hasFocus) {
        // cause a delay so that the keyboard has a time to show up
        // then the amount of remaining space is calculated
        // then scroll down
        Future.delayed(Duration(milliseconds: 500), () => scrollDown);
      }
    });
    // wait a bit to be build a list view , then scroll down to bottom
    Future.delayed(Duration(milliseconds: 500), () => scrollDown);
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    textController.dispose();

    super.dispose();
  }

  // scroll controller
  final ScrollController scrollController = ScrollController();
  void scrollDown() {
    scrollController.animateTo(
      scrollController.position.maxScrollExtent,
      duration: Duration(seconds: 1),
      curve: Curves.fastOutSlowIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(widget.receivedEmail),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsPage()),
              );
            },
            icon: Icon(
              Icons.settings,
              color: Theme.of(context).colorScheme.inversePrimary,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          _buildUserInput(),
        ],
      ),
    );
  }

  // build message list
  Widget _buildMessageList() {
    String senderId = authService.user!.uid;
    return StreamBuilder(
      stream: chatService.getMessages(widget.receiverID, senderId),
      builder: (context, snapshot) {
        // if error occur
        if (snapshot.hasError) {
          return Center(child: Text("Error occur"));
        }

        // loading
        if (ConnectionState == ConnectionState.waiting) {
          return Center(child: Text("Loading.."));
        }

        // then display each message
        return ListView(
          controller: scrollController,
          children: snapshot.data!.docs
              .map((doc) => _buildMessageItem(doc))
              .toList(),
        );
      },
    );
  }

  Widget _buildMessageItem(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // get current user
    bool isCurrentUser = data['senderID'] == authService.user!.uid;

    // align the message to right if the sender is current user, other wise to the left
    var alignment = isCurrentUser
        ? Alignment.centerRight
        : Alignment.centerLeft;

    return Container(
      alignment: alignment,
      child: Column(
        crossAxisAlignment: isCurrentUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          ChatBubble(
            message: data['message'],
            isCurrentUser: isCurrentUser,
            onDoubleTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildUserInput() {
    // text field should take most of the space

    return Padding(
      padding: const EdgeInsets.only(bottom: 40.0, right: 20),
      child: Row(
        children: [
          Expanded(
            child: MyTextField(
              focusNode: myFocusNode,
              controller: textController,
              hintText: 'Type a message..',
              obscureText: false,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: sendMessage,
              icon: Icon(Icons.arrow_upward, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
