#  Gemini AI MVVM Assistant

A production-ready, highly secure, and feature-rich Multimodal AI Chatbot application built using Flutter. This project demonstrates enterprise-level architecture practices, asynchronous stream handling, device hardware integration, and cloud backend security mechanisms.

---

##  Key Features

- ** Advanced AI Engine**: Powered by Google Gemini (`gemini-2.5-flash`) via the official **Firebase AI Logic** library.
- ** Real-Time Streaming**: Implements chunk-by-chunk typing responses using `generateContentStream()` for an instant ChatGPT-like user experience.
- ** Multimodal Capabilities**: Select images from the Gallery or Camera using `image_picker` to analyze objects, code, or data with AI.
- ** Voice & Audio Suite**: Full hands-free experience with dynamic Voice-to-Text input (Speech Recognition) and Text-to-Voice output (AI Read Aloud).
- ** Multi-Session Chats**: Supports multiple active chat rooms via a structural Sidebar Navigation Drawer with auto-generated session titles.
- ** Enterprise Security**: Secured against API extraction, script loops, and pricing fraud using **Firebase App Check** (Play Integrity for Android & App Attest for iOS).

---

##  Architecture Blueprint (MVVM Pattern)

The project separates concerns strictly based on the **Model-View-ViewModel** pattern coupled with **Provider State Management** for decoupling code and ensuring testability:

```text
lib/
├── models/         # Pure data templates (ChatMessage, ChatSession)
├── view_models/    # Core Brain (Firebase AI Streams, Providers States)
├── views/          # Dumb UI Interface layer 
│   └── widgets/    # Reusable small widgets (ChatBubbleWidget)
└── main.dart       # Lightweight root configuration injection
```

---

##  Tech Stack & Dependencies

- **Framework**: Flutter & Dart (Object-Oriented Architecture)
- **State Engine**: `provider`
- **AI Integration**: `firebase_core`, `firebase_ai`
- **Security Check**: `firebase_app_check`
- **Hardware Integrations**: `image_picker`, `speech_to_text`, `flutter_tts`

---

##  Installation & Security Notes

1. Clone the repository:
   ```bash
   git clone https://github.com
   ```
2. Fetch required dart packages:
   ```bash
   flutter pub get
   ```
3. Run the configuration command to link with your Firebase Project console:
   ```bash
   flutterfire configure
   ```
   *Note: For security and safety reasons, the `lib/firebase_options.dart` file has been hidden and ignored via `.gitignore` to prevent database production credential leaks.*

4. Ensure **Vertex AI / Firebase AI Logic API** is active on your Google Cloud platform before running the app.
