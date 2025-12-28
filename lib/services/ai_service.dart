import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../core/constants/app_strings.dart';

class AiService {
  static GenerativeModel? _model;
  static ChatSession? _chatSession;
  static bool get isConfigured => dotenv.env['GEMINI_API_KEY'] != null;

  static Future<void> init() async {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey != null) {
      _model = GenerativeModel(
        model: 'gemini-pro',
        apiKey: apiKey,
      );
    }
  }

  static void startChat({String context = ''}) {
    if (_model == null) return;

    final history = <Content>[];
    if (context.isNotEmpty) {
      history.add(Content.text('System Context: $context'));
      history.add(Content.model([
        TextPart('Understood. I will use this context for our conversation.')
      ]));
    }

    _chatSession = _model!.startChat(history: history);
  }

  static Future<String> sendMessage(String message) async {
    if (_model == null) await init();

    if (_model == null) {
      return AppStrings.apiKeyNotFound;
    }

    if (_chatSession == null) {
      startChat();
    }

    try {
      final content = Content.text(message);
      final response = await _chatSession!.sendMessage(content);
      return response.text ?? AppStrings.noAiResponse;
    } catch (e) {
      return '${AppStrings.aiRequestError}: $e';
    }
  }
}
