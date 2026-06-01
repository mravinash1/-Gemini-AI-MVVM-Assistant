import 'dart:typed_data';
import 'package:firebase_ai/firebase_ai.dart' hide ChatSession;
import 'package:flutter/material.dart';
import '../models/chat_model.dart';

class AIChatProvider extends ChangeNotifier {
  final List<ChatSession> _sessions = [];
  String? _currentSessionId;
  bool _isLoading = false;

  List<ChatSession> get sessions => _sessions;
  bool get isLoading => _isLoading;

  // Current active session getter
  ChatSession? get currentSession {
    if (_currentSessionId == null || _sessions.isEmpty) return null;
    return _sessions.firstWhere((s) => s.id == _currentSessionId);
  }

  AIChatProvider() {
    createNewSession(); 
  }

  void createNewSession() {
    final newId = DateTime.now().millisecondsSinceEpoch.toString();
    final newSession = ChatSession(
      id: newId,
      title: "New Chat ${sessions.length + 1}",
      messages: [],
    );
    _sessions.add(newSession);
    _currentSessionId = newId;
    notifyListeners();
  }

  void switchSession(String id) {
    _currentSessionId = id;
    notifyListeners();
  }

  void deleteSession(String id) {
    _sessions.removeWhere((s) => s.id == id);
    if (_currentSessionId == id) {
      _currentSessionId = _sessions.isNotEmpty ? _sessions.first.id : null;
      if (_currentSessionId == null) createNewSession();
    }
    notifyListeners();
  }

  Future<void> sendMessage(String prompt) async {
    if (prompt.trim().isEmpty || currentSession == null) return;

    final session = currentSession!;
    
    // Update title based on first query
    bool isFirstMessage = session.messages.isEmpty;
    String finalTitle = isFirstMessage 
        ? (prompt.length > 18 ? "${prompt.substring(0, 15)}..." : prompt) 
        : session.title;

    session.messages.add(ChatMessage(text: prompt, isUser: true));
    _isLoading = true;
    notifyListeners();

    session.messages.add(ChatMessage(text: "", isUser: false));
    int aiMessageIndex = session.messages.length - 1;
    notifyListeners();

    try {
      final firebaseAi = FirebaseAI.googleAI();
      final model = firebaseAi.generativeModel(
        model: 'gemini-2.5-flash',
        generationConfig: GenerationConfig(temperature: 0.7, maxOutputTokens: 2000),
      );

      final responseStream = model.generateContentStream([Content.text(prompt)]);

      await for (final chunk in responseStream) {
        if (chunk.text != null) {
          session.messages[aiMessageIndex] = ChatMessage(
            text: session.messages[aiMessageIndex].text + chunk.text!,
            isUser: false,
          );
          notifyListeners();
        }
      }
    } catch (e) {
      session.messages[aiMessageIndex] = ChatMessage(text: "Error: $e", isUser: false);
      notifyListeners();
    } finally {
      // Title logic assignment
      if (isFirstMessage) {
        int index = _sessions.indexWhere((s) => s.id == session.id);
        if (index != -1) {
          _sessions[index] = ChatSession(id: session.id, title: finalTitle, messages: session.messages);
        }
      }
      _isLoading = false;
      notifyListeners();
    }
  }



Future<void> sendMessageWithImage(String prompt, List<int>? imageBytes, String? mimeType) async {
  if (prompt.trim().isEmpty && imageBytes == null) return;
  if (currentSession == null) return;

  final session = currentSession!;
  bool isFirstMessage = session.messages.isEmpty;

  // 1. User Message Preview Setup
  String displayPrompt = prompt;
  if (imageBytes != null && prompt.isEmpty) {
    displayPrompt = "📸 Sent an image for analysis";
  }
  
  session.messages.add(ChatMessage(text: displayPrompt, isUser: true));
  _isLoading = true;
  notifyListeners();

  session.messages.add(ChatMessage(text: "", isUser: false));
  int aiMessageIndex = session.messages.length - 1;
  notifyListeners();

  try {
    final firebaseAi = FirebaseAI.googleAI();
    final model = firebaseAi.generativeModel(
      model: 'gemini-2.5-flash',
      generationConfig: GenerationConfig(temperature: 0.7, maxOutputTokens: 2000),
    );

    // 2. Multimodal Parts Array Initialize
    final List<Part> parts = [];

    // FIX HERE: Using InlineDataPart for firebase_ai plugin
    if (imageBytes != null && mimeType != null) {
      parts.add(InlineDataPart(mimeType, Uint8List.fromList(imageBytes)));
    }
    
    if (prompt.isNotEmpty) {
      parts.add(TextPart(prompt));
    }

    // 3. Stream Execute
    final responseStream = model.generateContentStream([Content(null, parts)]);

    await for (final chunk in responseStream) {
      if (chunk.text != null) {
        session.messages[aiMessageIndex] = ChatMessage(
          text: session.messages[aiMessageIndex].text + chunk.text!,
          isUser: false,
        );
        notifyListeners();
      }
    }
  } catch (e) {
    session.messages[aiMessageIndex] = ChatMessage(text: "Error in Image Analysis: $e", isUser: false);
    notifyListeners();
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}





  
}