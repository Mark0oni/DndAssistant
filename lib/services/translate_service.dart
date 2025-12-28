import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../data/api/api_exceptions.dart';

/// Сервис для перевода текста через backend
class TranslateService {
  static String get baseUrl {
    final url = dotenv.env['API_BASE_URL']?.trim() ??
        dotenv.env['API_BASE_URI']?.trim();
    if (url != null && url.isNotEmpty) {
      return url;
    }
    return 'http://localhost:3000/api';
  }

  static const Duration _timeout = Duration(seconds: 30);
  static const int _maxTextLength = 5000;

  /// Переводит текст с английского на русский
  /// Разбивает длинный текст на части, если необходимо
  static Future<String> translate(String text, {String target = 'ru'}) async {
    if (text.isEmpty) {
      return text;
    }

    if (text.length <= _maxTextLength) {
      return await _translateChunk(text, target: target);
    }

    final chunks = _splitText(text, _maxTextLength);
    final translatedChunks = <String>[];

    for (final chunk in chunks) {
      final translated = await _translateChunk(chunk, target: target);
      translatedChunks.add(translated);
    }

    return translatedChunks.join('');
  }

  /// Переводит один фрагмент текста
  static Future<String> _translateChunk(String text,
      {String target = 'ru'}) async {
    final url = '$baseUrl/translate';
    final requestBody = {
      'text': text,
      'target': target,
    };

    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(requestBody),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final translatedText = data['translatedText'] as String?;
        if (translatedText != null && translatedText.isNotEmpty) {
          return translatedText;
        }
        throw ServerException('Пустой ответ от сервера перевода');
      } else {
        throw NetworkException(
          'Ошибка перевода: ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException {
      throw NetworkException('Нет подключения к интернету');
    } on NetworkException {
      rethrow;
    } on ServerException {
      rethrow;
    } catch (e) {
      throw NetworkException('Ошибка при переводе: ${e.toString()}');
    }
  }

  /// Разбивает текст на части по предложениям, стараясь не превышать maxLength
  static List<String> _splitText(String text, int maxLength) {
    if (text.length <= maxLength) return [text];

    final chunks = <String>[];
    int start = 0;

    while (start < text.length) {
      int end = start + maxLength;

      if (end >= text.length) {
        chunks.add(text.substring(start));
        break;
      }

      final lastPeriod = text.lastIndexOf('.', end);
      final lastNewline = text.lastIndexOf('\n', end);
      final lastBreak = lastPeriod > lastNewline ? lastPeriod : lastNewline;

      if (lastBreak > start) {
        end = lastBreak + 1;
      }

      chunks.add(text.substring(start, end));
      start = end;
    }

    return chunks;
  }

  /// Проверяет доступность сервиса перевода
  static Future<bool> checkAvailability() async {
    try {
      await _translateChunk('test', target: 'ru');
      return true;
    } catch (_) {
      return false;
    }
  }
}
