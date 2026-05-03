import 'package:dnd_assistant/data/api/api_exceptions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiException hierarchy', () {
    test('toString returns message', () {
      const e = ApiException('hello', statusCode: 400);
      expect(e.toString(), 'hello');
      expect(e.statusCode, 400);
    });

    test('subtypes preserve hierarchy', () {
      expect(const NetworkException('n'), isA<ApiException>());
      expect(const ValidationException('v'), isA<ApiException>());
      expect(const UnauthorizedException('u'), isA<ApiException>());
      expect(const ForbiddenException('f'), isA<ApiException>());
      expect(const NotFoundException('nf'), isA<ApiException>());
      expect(const ServerException('s'), isA<ApiException>());
    });
  });
}
