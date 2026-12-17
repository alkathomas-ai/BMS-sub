import 'package:bms_core/bms_core.dart';
import 'package:bms_network/bms_network.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _bad(int status, [Object? data]) {
  final req = RequestOptions(path: '/x');
  return DioException(
    requestOptions: req,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(requestOptions: req, statusCode: status, data: data),
  );
}

void main() {
  test('timeouts map to NetworkException', () {
    final e = DioException(
      requestOptions: RequestOptions(path: '/'),
      type: DioExceptionType.connectionTimeout,
    );
    expect(mapDioException(e), isA<NetworkException>());
  });

  test('422 carries field errors from the error envelope', () {
    final ex = mapDioException(
      _bad(422, {
        'error': {
          'message': 'Invalid',
          'fields': {'title': 'Required'},
        },
      }),
    );
    expect(ex, isA<ValidationException>());
    expect((ex as ValidationException).fieldErrors['title'], 'Required');
  });

  test('status codes map to typed exceptions', () {
    expect(mapDioException(_bad(401)), isA<UnauthorizedException>());
    expect(mapDioException(_bad(403)), isA<ForbiddenException>());
    expect(mapDioException(_bad(404)), isA<NotFoundException>());
    expect(
      mapDioException(
        _bad(409, {
          'error': {'message': 'Already assigned'},
        }),
      ),
      isA<ConflictException>(),
    );
    expect(mapDioException(_bad(503)), isA<ServerException>());
  });

  test('Result.guard converts exceptions into failures', () async {
    final r = await Result.guard<int>(() async => throw const ConflictException('taken'));
    expect(r.failureOrNull, isA<ConflictFailure>());
  });
}
