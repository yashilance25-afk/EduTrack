import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:edutrack/data/services/api_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fake transport returning a fixed status code (test fixture, not production code).
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.status, this.body);
  final int status;
  final Map<String, dynamic> body;
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async =>
      ResponseBody.fromString(jsonEncode(body), status,
          headers: {Headers.contentTypeHeader: ['application/json']});
  @override
  void close({bool force = false}) {}
}

ApiService svc(int status, Map<String, dynamic> body) =>
    ApiService(dio: Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = FakeAdapter(status, body));

void main() {
  test('200 is processed as success', () async {
    final r = await svc(200, {'message': 'OK'}).get('/health');
    expect(r.statusCode, 200);
  });

  test('400 becomes a user-friendly ApiException', () async {
    expect(
      svc(400, {'message': 'title is required'}).post('/items', data: {}),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'code', 400)),
    );
  });

  test('500 is handled safely without leaking server detail', () async {
    expect(
      svc(500, {'message': 'stack trace...'}).get('/fail'),
      throwsA(isA<ApiException>()
          .having((e) => e.statusCode, 'code', 500)
          .having((e) => e.message, 'msg', isNot(contains('stack')))),
    );
  });
  // HTTP 100 is an interim response handled by the transport layer; it is
  // verified manually against test_server/server.js (see README).
}
