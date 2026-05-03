import 'package:http/http.dart' as http;

import '../core/constants/app_strings.dart';
import '../data/api/api_exceptions.dart';
import '../data/api/api_service.dart';
import '../core/config/app_config.dart';

/// Сервис для перевода текста через backend (требуется JWT)
class TranslateService {
  static String get baseUrl {
    final url = AppConfig.apiBaseUrl.trim();
    if (url.isNotEmpty) {
      return url;
    }
    throw const NetworkException(
      AppStrings.apiBaseUrlMissing,
    );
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

  static Future<String> _translateChunk(
    String text, {
    String target = 'ru',
  }) async {
    try {
      final data = await ApiService.translateText(
        text: text,
        target: target,
      ).timeout(_timeout);
      final translatedText = data['translatedText'] as String?;
      if (translatedText != null && translatedText.isNotEmpty) {
        return _sanitizeMarkdownFormatting(translatedText);
      }
      throw const ServerException(AppStrings.translateServerEmptyResponse);
    } on UnauthorizedException catch (e) {
      throw NetworkException(e.message, statusCode: e.statusCode);
    } on ForbiddenException catch (e) {
      throw NetworkException(e.message, statusCode: e.statusCode);
    } on ValidationException catch (e) {
      throw NetworkException(e.message, statusCode: e.statusCode);
    } on ServerException {
      rethrow;
    } on ApiException catch (e) {
      throw NetworkException(e.message, statusCode: e.statusCode);
    } on http.ClientException {
      throw const NetworkException(AppStrings.noInternetTranslate);
    } catch (e) {
      throw NetworkException('${AppStrings.translateErrorPrefix}${e.toString()}');
    }
  }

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

  static String _sanitizeMarkdownFormatting(String input) {
    var text = input.trim();
    if (text.isEmpty) return text;

    // Убираем markdown-разметку, которую иногда возвращает переводчик
    text = text.replaceAllMapped(
      RegExp(r'\[([^\]]+)\]\(([^)]+)\)'),
      (m) => (m.group(1) ?? '').trim(),
    );
    text = text.replaceAllMapped(
      RegExp(r'```([\s\S]*?)```'),
      (m) => (m.group(1) ?? '').trim(),
    );
    text = text.replaceAllMapped(
      RegExp(r'`([^`]+)`'),
      (m) => (m.group(1) ?? '').trim(),
    );
    text = text.replaceAllMapped(
      RegExp(r'^\s{0,3}#{1,6}\s*(.+)$', multiLine: true),
      (m) => (m.group(1) ?? '').trim(),
    );
    text = text.replaceAllMapped(
      RegExp(r'^\s{0,3}>\s?(.*)$', multiLine: true),
      (m) => (m.group(1) ?? '').trim(),
    );
    text = text.replaceAllMapped(
      RegExp(r'\*\*([\s\S]*?)\*\*'),
      (m) => (m.group(1) ?? '').trim(),
    );
    text = text.replaceAllMapped(
      RegExp(r'__([\s\S]*?)__'),
      (m) => (m.group(1) ?? '').trim(),
    );
    text = text.replaceAllMapped(
      RegExp(r'(?<=\s|^)\*([^*\n]+)\*(?=\s|$)'),
      (m) => (m.group(1) ?? '').trim(),
    );
    text = text.replaceAllMapped(
      RegExp(r'(?<=\s|^)_([^_\n]+)_(?=\s|$)'),
      (m) => (m.group(1) ?? '').trim(),
    );
    text = text.replaceAllMapped(
      RegExp(r'~~([\s\S]*?)~~'),
      (m) => (m.group(1) ?? '').trim(),
    );
    text = text.replaceAll(RegExp(r'^\s*([-*_]\s*){3,}$', multiLine: true), '');

    return text;
  }

  static Future<bool> checkAvailability() async {
    try {
      await _translateChunk('test', target: 'ru');
      return true;
    } catch (_) {
      return false;
    }
  }
}
