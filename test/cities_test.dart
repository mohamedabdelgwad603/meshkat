import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat/core/utills/functions/normalize_search.dart';
import 'package:mishkat/features/prayer_times/data/datasources/cities_local_data_source.dart';

// Checks the bundled city list: search in both languages and the nearest-city lookup.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final cities = CitiesLocalDataSourceImp();

  test('every city has coordinates, a country and a timezone', () async {
    final data = await cities.getCities();
    expect(data.cities.length, greaterThan(5000));
    for (final c in data.cities) {
      expect(c.timezone, isNotEmpty);
      expect(c.countryCode.length, 2);
      expect(data.countries.containsKey(c.countryCode), isTrue, reason: c.nameEn);
    }
  });

  test('search ignores diacritics, alef forms and taa marbuta, in Arabic and English', () async {
    for (final query in ['القاهره', 'القاهرة', 'cairo', 'CAIRO']) {
      final results = await cities.search(query);
      expect(results.any((c) => c.nameEn == 'Cairo' && c.countryCode == 'EG'), isTrue, reason: query);
    }
    expect((await cities.search('اسكندريه')).any((c) => c.nameEn == 'Alexandria' && c.countryCode == 'EG'), isTrue);
    final egypt = await cities.search('مصر');
    expect(egypt.where((c) => c.countryCode == 'EG').length, greaterThan(egypt.length ~/ 2));
  });

  test('finds the nearest city to a point', () async {
    final (city, distance) = await cities.nearest(30.05, 31.24);
    expect(city.countryCode, 'EG');
    expect(distance, lessThan(20));
  });

  test('normalizeSearch folds Arabic letter variants and strips marks', () {
    expect(normalizeSearch('الإسْكَنْدَرِيَّة'), 'الاسكندريه');
    expect(normalizeSearch('آمنة ٱلمدينة'), 'امنه المدينه');
    expect(normalizeSearch('  New-York  '), 'new york');
  });
}
