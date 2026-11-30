import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:people_book/data/people_api.dart';

class FakeClient extends http.BaseClient {
  FakeClient(this.responseBody, this.statusCode);
  
  final String responseBody;
  final int statusCode;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(
      Stream.value(responseBody.codeUnits),
      statusCode,
    );
  }
}

void main() {
  group('PeopleApi', () {
    late String fixtureBody;

    setUpAll(() async {
      final fixture = File('test/fixtures/people.json');
      fixtureBody = await fixture.readAsString();
    });

    test('getPeople parses valid response', () async {
      final client = FakeClient(fixtureBody, 200);
      final api = PeopleApi(client: client);

      final result = await api.getPeople(seed: 'lab12');

      expect(result.people, hasLength(3));
      expect(result.seed, 'lab12');
      expect(result.page, 1);
    });

    test('getPeople handles 500 error', () async {
      final client = FakeClient('error', 500);
      final api = PeopleApi(client: client);

      expect(
        () => api.getPeople(seed: 'lab12'),
        throwsA(isA<ApiException>()),
      );
    });

    test('getPeople handles malformed JSON', () async {
      final client = FakeClient('not json', 200);
      final api = PeopleApi(client: client);

      expect(
        () => api.getPeople(seed: 'lab12'),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
