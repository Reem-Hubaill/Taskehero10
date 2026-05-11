import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taskhero/services/chat/chatting_servise.dart';
import 'package:taskhero/services/session.dart';


class ChatPage extends StatefulWidget {
  final String receiverId;
  final String receiverName;

  const ChatPage({
    super.key,
    required this.receiverId,
    required this.receiverName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  int lastMessageCount = 0; // in app notification

  final ChatService _chatService = ChatService();
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    String parentId = AppSession.userRole == "parent"
        ? AppSession.userId!
        : AppSession.parentId!;

    String childId = AppSession.userRole == "child"
        ? AppSession.userId!
        : widget.receiverId;

    return Scaffold(
      backgroundColor: Color(0xFFD9E4F5),
      appBar: AppBar(
        title: Text(widget.receiverName),
        backgroundColor: Color(0xFFD9E4F5),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: _chatService.getMessages(parentId, childId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return SizedBox();

                final messages = snapshot.data!.docs;
                markMessagesAsRead(messages);

                // 👇 detect new message
                if (messages.length > lastMessageCount) {
                  lastMessageCount = messages.length;
                  final lastMessage =
                      messages.last.data() as Map<String, dynamic>;
                  final senderId = lastMessage['senderId'];

                  if (senderId != AppSession.userId) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      showTopNotification(
                        "📩 New message from ${widget.receiverName}",
                      );
                    });
                  }
                }

                return ListView(
                  children: messages.map((doc) {
                    final data = doc.data() as Map;

                    bool isMe = data['senderId'] == AppSession.userId;

                    return Align(
                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 8,
                        ),

                        decoration: BoxDecoration(
                          color: isMe ? Colors.blue : Colors.grey[300],

                          // 👇 THIS is the radius
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: Radius.circular(isMe ? 16 : 0),
                            bottomRight: Radius.circular(isMe ? 0 : 16),
                          ),
                        ),

                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                data['message'],
                                style: TextStyle(
                                  color: isMe ? Colors.white : Colors.black,
                                ),
                              ),
                            ),

                            if (isMe) ...[
                              const SizedBox(width: 6),

                              Icon(
                                data['isRead'] == true
                                    ? Icons
                                          .done_all // double tick
                                    : Icons.done, // single tick
                                size: 16,
                                color: data['isRead'] == true
                                    ? Colors.blue
                                    : Colors.white,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),

          Row(
            children: [
              Expanded(child: TextField(controller: _controller)),
              IconButton(
                icon: Icon(Icons.send),
                onPressed: () {
                  _chatService.sendMessage(
                    receiverId: widget.receiverId,
                    message: _controller.text,
                  );
                  _controller.clear();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void showTopNotification(String message) {
    final overlay = Overlay.of(context);

    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 60,
        left: 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(message, style: const TextStyle(color: Colors.white)),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    // auto remove after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      overlayEntry.remove();
    });
  }

  void markMessagesAsRead(List messages) {
    for (var doc in messages) {
      final data = doc.data() as Map<String, dynamic>;

      if (data['receiverId'] == AppSession.userId && data['isRead'] == false) {
        doc.reference.update({'isRead': true});
      }
    }
  }
}
