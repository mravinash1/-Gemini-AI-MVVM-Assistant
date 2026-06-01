import 'package:firebase_ai_app/models/chat_model.dart';
import 'package:flutter/material.dart';

class ChatBubbleWidget extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback onSpeakTrigger;
  
  const ChatBubbleWidget({
    super.key, 
    required this.message, 
    required this.onSpeakTrigger,
  });

  @override
  Widget build(BuildContext context) {
    final bool isUser = message.isUser;
    
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // 💬 Chat Bubble Layout
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.76,
            ),
            decoration: BoxDecoration(
              color: isUser 
                  ? const Color(0xff10a37f) // ChatGPT Green for User
                  : Colors.white.withOpacity(0.09), // Dark Grey for AI
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isUser ? 16 : 0),
                bottomRight: Radius.circular(isUser ? 0 : 16),
              ),
            ),
            child: message.text.isEmpty && !isUser
                ? const SizedBox(
                    width: 16, 
                    height: 16, 
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : SelectionArea(
                    child: Text(
                      message.text, 
                      style: const TextStyle(
                        fontSize: 15, 
                        height: 1.35, 
                        color: Colors.white70,
                      ),
                    ),
                  ),
          ),
          
          // 🔊 Audio/Speaker Button under AI message
          if (!isUser && message.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 6),
              child: InkWell(
                onTap: onSpeakTrigger,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.volume_up, size: 14, color: Colors.white38),
                      SizedBox(width: 4),
                      Text(
                        "Speak Response", 
                        style: TextStyle(fontSize: 11, color: Colors.white38),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
