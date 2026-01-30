import 'dart:io';

enum MessageType {
  system,
  user,
}

class ChatMessage {
  final String text;
  final MessageType type;
  final File? file;

  const ChatMessage({
    required this.text,
    required this.type,
    this.file,
  });
}
