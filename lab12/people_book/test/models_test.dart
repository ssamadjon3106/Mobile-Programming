import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/person.dart';
import 'package:people_book/models/people_page.dart';

void main() {
  group('Person and PeoplePage', () {
    late Map<String, dynamic> fixtureJson;

    setUpAll(() async {
      final fixture = File('test/fixtures/people.json');
      final content = await fixture.readAsString();
      fixtureJson = jsonDecode(content) as Map<String, dynamic>;
    });

    test('Person parses fixture with String postcode and double coordinates', () {
      final peopleList = fixtureJson['results'] as List<dynamic>;
      final first = peopleList[0] as Map<String, dynamic>;

      final person = Person.fromJson(first);

      expect(person.firstName, isNotEmpty);
      expect(person.postcode, isA<String>());
      expect(person.latitude, isA<double>());
      expect(person.longitude, isA<double>());
      expect(person.idValue, isA<String?>());
    });

    test('PeoplePage parses fixture with results and info', () {
      final peoplePage = PeoplePage.fromJson(fixtureJson);

      expect(peoplePage.people, isNotEmpty);
      expect(peoplePage.people.length, 3);
      expect(peoplePage.seed, 'lab12');
      expect(peoplePage.page, 1);
      expect(peoplePage.results, 3);
    });

    test('Person fromJson does not crash with null id.value', () {
      final peopleList = fixtureJson['results'] as List<dynamic>;
      
      for (final person in peopleList) {
        expect(() => Person.fromJson(person as Map<String, dynamic>), returnsNormally);
      }
    });
  });
}
