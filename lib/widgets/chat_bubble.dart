import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_filex/open_filex.dart';

import '../models/chat_message.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.type == MessageType.user;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: isUser ? Colors.blue : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Message text
            Text(
              message.text,
              style: TextStyle(
                color: isUser ? Colors.white : Colors.black,
                fontSize: 14,
              ),
            ),

            /// File actions
            if (message.file != null) ...[
              const SizedBox(height: 8),

              /// OPEN button (this is the "download-like" action)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isUser ? Colors.white : Colors.blue,
                  foregroundColor:
                      isUser ? Colors.blue : Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                onPressed: () {
                  OpenFilex.open(message.file!.path);
                },
                icon: const Icon(Icons.open_in_new),
                label: const Text("Open image"),
              ),

              const SizedBox(height: 6),

              /// SHARE button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isUser ? Colors.white70 : Colors.blue.shade700,
                  foregroundColor:
                      isUser ? Colors.blue : Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                onPressed: () {
                  Share.shareXFiles(
                    [XFile(message.file!.path)],
                  );
                },
                icon: const Icon(Icons.share),
                label: const Text("Share"),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
