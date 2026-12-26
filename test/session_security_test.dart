import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:limbo_ui_flutter/limbo_ui_flutter.dart';


class _MemoryStorage implements TokenStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

class _FakeAdapter implements HttpClientAdapter {
  Future<ResponseBody> Function(RequestOptions) handler;
  final List<RequestOptions> requests = [];

  _FakeAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, Map<String, dynamic> body) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

void main() {
  late _MemoryStorage storage;
  late SessionStore store;
  late _FakeAdapter adapter;
  late Dio dio;
  late int expired;

  setUp(() async {
    storage = _MemoryStorage();
    store = SessionStore(storage);
    await store.save(accessToken: 'a-access', refreshToken: 'a-refresh');
    expired = 0;
    adapter = _FakeAdapter((_) async => _json(200, {'data': {}}));
    final options = BaseOptions(baseUrl: 'http://test/api/v1');
    dio = Dio(options)..httpClientAdapter = adapter;
    dio.interceptors.add(
      AuthInterceptor(
        session: store,
        refresher: SessionRefresher(
          dio: Dio(options)..httpClientAdapter = adapter,
          store: store,
        ),
        onTokenExpired: () async => expired++,
      )..attach(dio),
    );
  });

  String? sentToken() =>
      adapter.requests.last.headers['Authorization'] as String?;

  test('a public request leaves without the token and its 401 is ignored',
      () async {
    adapter.handler = (_) async => _json(401, {});

    await expectLater(
      dio.get<dynamic>(
        '/products',
        options: Options(extra: {AuthInterceptor.requiresAuthKey: false}),
      ),
      throwsA(isA<DioException>()),
    );

    expect(sentToken(), isNull);
    expect(adapter.requests, hasLength(1));
    expect(expired, 0);
  });

  test('the token never travels to another origin', () async {
    await dio.get<dynamic>('https://otro.example/api/v1/orders');
    expect(sentToken(), isNull);

    await dio.get<dynamic>('/orders');
    expect(sentToken(), 'Bearer a-access');
  });

  test('a new session without refresh token drops the previous one', () async {
    await store.save(accessToken: 'b-access');

    expect(await store.readRefreshToken(), isNull);
  });

  for (final rejected in [false, true]) {
    test(
        'a late ${rejected ? 'rejection' : 'renewal'} of the previous session '
        'does not touch the new one', () async {
      final answer = Completer<ResponseBody>();
      final refreshStarted = Completer<void>();
      adapter.handler = (o) {
        if (!o.path.endsWith('/auth/refresh')) {
          return Future.value(_json(401, {}));
        }
        refreshStarted.complete();
        return answer.future;
      };

      final request = dio.get<dynamic>('/orders');
      final done = expectLater(request, throwsA(isA<DioException>()));
      await refreshStarted.future;
      await store.save(accessToken: 'b-access', refreshToken: 'b-refresh');
      answer.complete(
        rejected
            ? _json(401, {'code': 'refresh_invalid'})
            : _json(200, {
                'data': {'token': 'a-new', 'refresh_token': 'a-new-refresh'},
              }),
      );
      await done;

      expect(await store.readAccessToken(), 'b-access');
      expect(await store.readRefreshToken(), 'b-refresh');
      expect(expired, 0);
    });
  }

  test('the log keeps no body, query, id or server message', () async {
    ApiLogger.clearLogs();
    adapter.handler =
        (_) async => _json(422, {'message': 'correo secreto@example.com'});
    dio.interceptors.add(LoggingInterceptor());

    await expectLater(
      dio.patch<dynamic>(
        '/addresses/4815?q=busqueda-privada',
        data: {'current_password': 'clave-secreta'},
      ),
      throwsA(isA<DioException>()),
    );

    final log = ApiLogger.getLogs().join('\n');
    expect(log, contains('PATCH api/v1/addresses/{id}'));
    expect(log, contains('422'));
    for (final secret in [
      'clave-secreta',
      'secreto@example.com',
      'busqueda-privada',
      '4815',
      'a-access',
    ]) {
      expect(log, isNot(contains(secret)));
    }
  });
}
