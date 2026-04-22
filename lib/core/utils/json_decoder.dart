import 'dart:convert';

/// Утилита для безопасного декодирования JSON данных из строк
class JsonDecoder {
  /// Декодирует JSON строку в Map<String, int> с fallback значением
  static Map<String, int> decodeMapInt(
    String? raw,
    Map<String, int> fallback,
  ) {
    try {
      if (raw == null) return fallback;
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded
            .map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
      }
    } catch (_) {
      // Игнорируем ошибки декодирования и возвращаем fallback
    }
    return fallback;
  }

  /// Декодирует JSON строку в Map<String, bool>
  static Map<String, bool> decodeMapBool(String? raw) {
    try {
      if (raw == null) return {};
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v == true));
      }
    } catch (_) {
      // Игнорируем ошибки декодирования
    }
    return {};
  }

  /// Декодирует JSON строку в List<String>
  static List<String> decodeListString(String? raw) {
    try {
      if (raw == null) return [];
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {
      // Игнорируем ошибки декодирования
    }
    return [];
  }

  /// Декодирует JSON строку в List<Map<String, dynamic>>
  static List<Map<String, dynamic>> decodeListMap(String? raw) {
    try {
      if (raw == null) return [];
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((m) => m.map((k, v) => MapEntry(k.toString(), v)))
            .toList();
      }
    } catch (_) {
      // Игнорируем ошибки декодирования
    }
    return [];
  }

  /// Декодирует JSON строку в List<int>
  static List<int> decodeListInt(String? raw) {
    try {
      if (raw == null) return [];
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => (e as num).toInt()).toList();
      }
    } catch (_) {
      // Игнорируем ошибки декодирования
    }
    return [];
  }

  /// Декодирует JSON строку в Map<String, Map<String, int>> для spell slots
  static Map<String, Map<String, int>> decodeSpellSlots(String? raw) {
    try {
      if (raw == null) return {};
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final out = <String, Map<String, int>>{};
        decoded.forEach((k, v) {
          if (v is Map) {
            out[k.toString()] = {
              'max': ((v['max'] ?? 0) as num).toInt(),
              'used': ((v['used'] ?? 0) as num).toInt(),
            };
          }
        });
        return out;
      }
    } catch (_) {
      // Игнорируем ошибки декодирования
    }
    return {};
  }
}
