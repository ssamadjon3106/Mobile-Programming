import './person.dart';

class PeoplePage {
  const PeoplePage({
    required this.people,
    required this.seed,
    required this.page,
    required this.results,
  });

  final List<Person> people;
  final String seed;
  final int page;
  final int results;

  factory PeoplePage.fromJson(Map<String, dynamic> json) {
    final info = json['info'] as Map<String, dynamic>;
    final peopleList = (json['results'] as List<dynamic>)
        .map((p) => Person.fromJson(p as Map<String, dynamic>))
        .toList();

    return PeoplePage(
      people: peopleList,
      seed: info['seed'] as String,
      page: info['page'] as int,
      results: info['results'] as int,
    );
  }
}
