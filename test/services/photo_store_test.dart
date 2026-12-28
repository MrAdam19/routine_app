import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:routine_app/services/photo_store.dart';

void main() {
  late Directory root;
  late DevicePhotoStore store;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('photo_store_test');
    store = DevicePhotoStore(Directory(p.join(root.path, 'photos')));
  });

  tearDown(() => root.delete(recursive: true));

  final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 1, 2, 3]);

  test('noms acceptés et refusés', () {
    for (final ok in ['photo_1.jpg', 'a.png', 'x_9.webp']) {
      expect(isSafePhotoName(ok), isTrue, reason: ok);
    }
    for (final bad in [
      '',
      '.jpg',
      '../x.jpg',
      'a/b.jpg',
      r'a\b.jpg',
      'a.b.jpg',
      'A.jpg',
      'a.exe',
      'a.jpg\n',
      '${'a' * 65}.jpg',
    ]) {
      expect(isSafePhotoName(bad), isFalse, reason: bad);
    }
  });

  test('le format se lit dans le contenu, pas dans le nom', () {
    Uint8List of(List<int> b) => Uint8List.fromList(b);
    expect(photoExtensionOf(bytes), 'jpg');
    expect(
      photoExtensionOf(of([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])),
      'png',
    );
    expect(
      photoExtensionOf(of([...'RIFF'.codeUnits, 0, 0, 0, 0, ...'WEBP'.codeUnits])),
      'webp',
    );
    expect(photoExtensionOf(of('GIF89a'.codeUnits)), isNull);
    expect(photoExtensionOf(of([])), isNull);
  });

  test('écrire puis relire ; une photo absente ne donne pas d\'image', () async {
    await store.write('photo_1.jpg', bytes);

    expect(await store.read('photo_1.jpg'), bytes);
    expect(store.imageFor('photo_1.jpg'), isA<FileImage>());
    expect(store.imageFor('photo_2.jpg'), isNull);
    expect(store.imageFor(null), isNull);
    expect(await store.read('photo_2.jpg'), isNull);
    // Aucun fichier temporaire oublié.
    expect(
      Directory(p.join(root.path, 'photos')).listSync().map((e) => p.basename(e.path)),
      ['photo_1.jpg'],
    );
  });

  test('un nom qui sort du dossier est refusé', () async {
    await expectLater(store.write('../x.jpg', bytes), throwsArgumentError);
    expect(File(p.join(root.path, 'x.jpg')).existsSync(), isFalse);
    expect(store.imageFor('../x.jpg'), isNull);
    expect(await store.read('../x.jpg'), isNull);
  });

  test('le ménage ne garde que les photos utilisées', () async {
    await store.deleteUnreferenced({}); // dossier encore absent
    await store.write('a.jpg', bytes);
    await store.write('b.jpg', bytes);

    await store.deleteUnreferenced({'b.jpg'});

    expect(await store.read('a.jpg'), isNull);
    expect(await store.read('b.jpg'), bytes);
  });
}
