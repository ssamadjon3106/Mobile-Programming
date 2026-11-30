import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/people_page.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class PeopleApi {
  PeopleApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static const _host = 'randomuser.me';
  static const _fields = 'name,location,email,login,dob,phone,id,picture,nat';
  Future<PeoplePage> getPeople({
    required String seed,
    int page = 1,
    int results = 20,
    List<String> nats = const [],
  }) async {
    final uri = Uri.https(_host, '/api/1.4/', {
      'seed': seed, 'page': '$page', 'results': '$results', // 4.
      'inc': _fields, // 5.
      if (nats.isNotEmpty) 'nat': nats.join(','),
    });
    return PeoplePage.fromJson(await _get(uri));
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Request took too long. Please try again.');
        },
      );
      if (response.statusCode != 200) {
        throw ApiException('Server answered ${response.statusCode}');
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if (json['error'] case final String message) {
        throw ApiException(message);
      }
      return json;
    } on TimeoutException catch (e) {
      throw ApiException('Network timeout: ${e.message}');
    } on http.ClientException catch (e) {
      throw ApiException('Network error: Check your connection. ${e.message}');
    } on FormatException catch (e) {
      throw ApiException('Data error: Could not read the server response.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Unknown error: $e');
    }
  }
}
