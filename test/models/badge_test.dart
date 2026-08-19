import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/models/badge.dart';

void main() {
  group('kBadgeCatalog', () {
    test('n\'est pas vide', () {
      expect(kBadgeCatalog, isNotEmpty);
    });

    test('a des clés uniques', () {
      final keys = kBadgeCatalog.map((b) => b.key).toSet();
      expect(keys, hasLength(kBadgeCatalog.length));
    });

    test('a des seuils strictement croissants', () {
      for (var i = 1; i < kBadgeCatalog.length; i++) {
        expect(
          kBadgeCatalog[i].threshold,
          greaterThan(kBadgeCatalog[i - 1].threshold),
          reason: 'seuils désordonnés autour de l\'index $i',
        );
      }
    });

    test('n\'a que des seuils positifs', () {
      for (final badge in kBadgeCatalog) {
        expect(badge.threshold, greaterThan(0));
      }
    });
  });
}
