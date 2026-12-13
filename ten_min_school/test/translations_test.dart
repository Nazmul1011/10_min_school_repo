import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('English and Bangla have the same keys', () {
    Set<String> keys(String language) {
      Iterable<String> walk(Map<String, dynamic> map, String prefix) sync* {
        for (final MapEntry(:key, :value) in map.entries) {
          if (value is Map<String, dynamic>) {
            yield* walk(value, '$prefix$key.');
          } else {
            yield '$prefix$key';
          }
        }
      }

      final file = File('assets/translations/$language.json');
      return walk(
        jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
        '',
      ).toSet();
    }

    expect(keys('bn'), keys('en'));
  });
}
