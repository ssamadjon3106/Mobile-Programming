// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

Future<void> main() async {
  final uri = Uri.https('randomuser.me', '/api/1.4/', {
    'results': '3',
    'seed': 'lab12',
  });
  final response = await http.get(uri);
  final json = jsonDecode(response.body);
  final file = File('test/fixtures/people.json');
  await file.writeAsString(jsonEncode(json));
  print('Saved to test/fixtures/people.json');
}
