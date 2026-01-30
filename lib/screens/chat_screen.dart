import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:open_filex/open_filex.dart';

import '../models/chat_message.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/option_button.dart';
import 'package:image_picker/image_picker.dart';


class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  Uint8List? _originalImageBytes;
  bool _showCompressionButtons = false;

  final List<ChatMessage> _messages = [
    const ChatMessage(
      text: "👋 Welcome to All In One Chat",
      type: MessageType.system,
    ),
    const ChatMessage(
      text: "What do you want to do?",
      type: MessageType.system,
    ),
  ];

  void _onCompressSelected() async {
    setState(() {
      _messages.add(
        const ChatMessage(
          text: "Compress size",
          type: MessageType.user,
        ),
      );
      _messages.add(
        const ChatMessage(
          text: "📸 Please select an image to compress",
          type: MessageType.system,
        ),
      );
    });

    await Future.delayed(const Duration(milliseconds: 100));
    await _pickImage();
  }

final ImagePicker _imagePicker = ImagePicker();

Future<void> _pickImage() async {
  try {
    final XFile? picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 6000, // allow big images
    );

    if (picked == null) return;

    final file = File(picked.path);
    final imageBytes = await file.readAsBytes();

    _originalImageBytes = imageBytes;

    final sizeKB = (imageBytes.length / 1024).toStringAsFixed(2);

    setState(() {
      _messages.add(
        const ChatMessage(
          text: "📄 File selected",
          type: MessageType.system,
        ),
      );
      _messages.add(
        ChatMessage(
          text: "Name: ${picked.name}\nSize: $sizeKB KB",
          type: MessageType.system,
        ),
      );
      _messages.add(
        const ChatMessage(
          text: "Choose compression level:\n🔹 High\n🔹 Medium\n🔹 Low",
          type: MessageType.system,
        ),
      );
      _showCompressionButtons = true;
    });
  } catch (e) {
    setState(() {
      _messages.add(
        ChatMessage(
          text: "❌ Error selecting image\n$e",
          type: MessageType.system,
        ),
      );
    });
  }
}


Future<File> _saveCompressedImage(Uint8List bytes) async {
  // App-specific external storage
  final baseDir = await getExternalStorageDirectory();

  final imagesDir = Directory('${baseDir!.path}/AIO/images');

  if (!await imagesDir.exists()) {
    await imagesDir.create(recursive: true);
  }

  final file = File(
    '${imagesDir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg',
  );

  await file.writeAsBytes(bytes);

  return file;
}


  Future<void> _compressImage(int quality) async {
    if (_originalImageBytes == null) return;

    setState(() {
      _messages.add(
        const ChatMessage(
          text: "⏳ Compressing image...",
          type: MessageType.system,
        ),
      );
    });

    final compressedBytes = await compressImageIsolate(
      _originalImageBytes!,
      quality,
    );

    /// ❌ Do not return larger file
    if (compressedBytes.length >= _originalImageBytes!.length) {
      setState(() {
        _messages.add(
          const ChatMessage(
            text:
                "ℹ️ Image is already optimized.\nCompression would increase size.\nOriginal file kept.",
            type: MessageType.system,
          ),
        );
      });
      return;
    }

    final file = await _saveCompressedImage(compressedBytes);

    final originalSize =
        (_originalImageBytes!.length / 1024).toStringAsFixed(2);
    final compressedSize =
        (compressedBytes.length / 1024).toStringAsFixed(2);

    setState(() {
      _messages.add(
        ChatMessage(
          text:
              "✅ Compression done\nOriginal: $originalSize KB\nCompressed: $compressedSize KB",
          type: MessageType.system,
        ),
      );
      _messages.add(
        ChatMessage(
          text: "📥 Download / Share compressed image",
          type: MessageType.user,
          file: file,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("All In One Chat")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return ChatBubble(message: _messages[index]);
              },
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                OptionButton(
                  text: "📦 Compress size",
                  onTap: _onCompressSelected,
                ),
                if (_showCompressionButtons) ...[
                  OptionButton(
                    text: "🔹 High",
                    onTap: () {
                      _compressImage(40);
                      setState(() => _showCompressionButtons = false);
                    },
                  ),
                  OptionButton(
                    text: "🔹 Medium",
                    onTap: () {
                      _compressImage(60);
                      setState(() => _showCompressionButtons = false);
                    },
                  ),
                  OptionButton(
                    text: "🔹 Low",
                    onTap: () {
                      _compressImage(80);
                      setState(() => _showCompressionButtons = false);
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// =======================================================
/// 🔥 IMAGE COMPRESSION ISOLATE
/// =======================================================

Future<Uint8List> compressImageIsolate(
  Uint8List bytes,
  int quality,
) async {
  return compute(_compressLogic, {
    'bytes': bytes,
    'quality': quality,
  });
}
Future<void> _openImage(File file) async {
  await OpenFilex.open(file.path);
}

Uint8List _compressLogic(Map<String, dynamic> data) {
  final image = img.decodeImage(data['bytes']);
  if (image == null) {
    throw Exception("Failed to decode image");
  }

  final resized = (image.width > 1280)
      ? img.copyResize(image, width: 1280)
      : image;

  return Uint8List.fromList(
    img.encodeJpg(resized, quality: data['quality']),
  );
}
