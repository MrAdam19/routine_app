import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:routine_app/app_info.dart';

void main() {
  test('kAppVersion correspond à la version de pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match =
        RegExp(r'^version:\s*([0-9.]+)\+\d+', multiLine: true).firstMatch(pubspec);

    expect(match, isNotNull, reason: 'version introuvable dans pubspec.yaml');
    expect(kAppVersion, match!.group(1));
  });
}
