import 'dart:typed_data';
import 'package:firebase_ai_app/view_model/chat_view_model.dart';
import 'package:firebase_ai_app/widgets/chatBubble_widget.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

// Note: Ensure your data models (ChatMessage, ChatSession) and
// AIChatProvider are already imported or defined in your other files.

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();

  XFile? _selectedImage;
  Uint8List? _imageBytes;

  late stt.SpeechToText _speech;
  late FlutterTts _tts;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _tts = FlutterTts();
    _initVoiceEngines();
  }

  void _initVoiceEngines() async {
    await _tts.setLanguage(
      "hi-IN",
    ); // Mixed Hinglish engine text dictionary setup

    // Sahi method name aur proper syntax structure
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      await _tts.setSpeechRate(0.5); // iOS ke liye optimal natural speed
    } else {
      await _tts.setSpeechRate(
        0.45,
      ); // Android ke liye speech speed configuration
    }
  }

  void _speakAIResponse(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  void _toggleVoiceListening() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (status) => debugPrint('Mic Status: $status'),
        onError: (error) => debugPrint('Mic Error: $error'),
      );
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) => setState(() {
            _controller.text = result.recognizedWords;
          }),
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _selectImageMedia(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _selectedImage = image;
          _imageBytes = bytes;
        });
      }
    } catch (e) {
      debugPrint("Media Picker Failure: $e");
    }
  }

  void _autoScrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _speech.stop();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<AIChatProvider>(context);
    final activeSession = chatProvider.currentSession;
    _autoScrollDown();

    return Scaffold(
      appBar: AppBar(
        title: Text(activeSession?.title ?? 'Gemini AI Assistant'),
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_off_rounded, color: Colors.white70),
            onPressed: () => _tts.stop(),
            tooltip: 'Mute Voice Output',
          ),
        ],
      ),

      drawer: Drawer(
        child: Column(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xff10a37f)),
              child: Center(
                child: ListTile(
                  leading: Icon(Icons.bolt, size: 42, color: Colors.white),
                  title: Text(
                    'Chat Dashboard',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  subtitle: Text(
                    'Manage workflows',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add, color: Color(0xff10a37f)),
              title: const Text(
                'Create New Session',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: () {
                chatProvider.createNewSession();
                Navigator.pop(context);
              },
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: chatProvider.sessions.length,
                itemBuilder: (context, index) {
                  final session = chatProvider.sessions[index];
                  bool isSelected = session.id == activeSession?.id;
                  return ListTile(
                    selected: isSelected,
                    selectedTileColor: Colors.white.withOpacity(0.04),
                    leading: const Icon(Icons.chat_bubble_outline),
                    title: Text(
                      session.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                      onPressed: () => chatProvider.deleteSession(session.id),
                    ),
                    onTap: () {
                      chatProvider.switchSession(session.id);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: activeSession == null || activeSession.messages.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 64,
                          color: Colors.white24,
                        ),
                        SizedBox(height: 12),
                        Text(
                          "No active conversation logs.",
                          style: TextStyle(color: Colors.white38),
                        ),
                        Text(
                          "Attach a picture or input prompts to interact.",
                          style: TextStyle(color: Colors.white24, fontSize: 13),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: activeSession.messages.length,
                    itemBuilder: (context, index) {
                      final message = activeSession.messages[index];
                      return ChatBubbleWidget(
                        message: message,
                        onSpeakTrigger: () => _speakAIResponse(message.text),
                      );
                    },
                  ),
          ),

          if (_selectedImage != null && _imageBytes != null)
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      _imageBytes!,
                      width: 55,
                      height: 55,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Text(
                      "Photo Attached.\nAsk Gemini to extract details!",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white60,
                        height: 1.3,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.remove_circle,
                      color: Colors.redAccent,
                      size: 22,
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedImage = null;
                        _imageBytes = null;
                      });
                    },
                  ),
                ],
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                PopupMenuButton<ImageSource>(
                  icon: Icon(
                    Icons.add_photo_alternate_rounded,
                    color: Colors.white.withOpacity(0.65),
                    size: 26,
                  ),
                  onSelected: (source) => _selectImageMedia(source),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: ImageSource.gallery,
                      child: Row(
                        children: [
                          Icon(Icons.image, size: 20),
                          SizedBox(width: 10),
                          Text("Gallery"),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: ImageSource.camera,
                      child: Row(
                        children: [
                          Icon(Icons.camera_alt, size: 20),
                          SizedBox(width: 10),
                          Text("Camera"),
                        ],
                      ),
                    ),
                  ],
                ),

                CircleAvatar(
                  backgroundColor: _isListening
                      ? Colors.redAccent
                      : Colors.white.withOpacity(0.08),
                  radius: 20,
                  child: IconButton(
                    icon: Icon(
                      _isListening ? Icons.mic : Icons.mic_none,
                      color: Colors.white,
                      size: 18,
                    ),
                    onPressed: _toggleVoiceListening,
                  ),
                ),
                const SizedBox(width: 8),

                Expanded(
                  child: TextField(
                    controller: _controller,
                    maxLines: null,
                    decoration: InputDecoration(
                      hintText: _isListening
                          ? 'Streaming audio analysis...'
                          : 'Type message or ask about file...',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),

                      fillColor: Colors.white.withOpacity(0.06),
                      filled: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: const Color(0xff10a37f),
                  radius: 22,
                  child: IconButton(
                    icon: chatProvider.isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                    onPressed: chatProvider.isLoading
                        ? null
                        : () {
                            final text = _controller.text;
                            chatProvider.sendMessageWithImage(
                              text,
                              _imageBytes,
                              _selectedImage != null ? "image/jpeg" : null,
                            );
                            _controller.clear();
                            setState(() {
                              _selectedImage = null;
                              _imageBytes = null;
                            });
                          },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
