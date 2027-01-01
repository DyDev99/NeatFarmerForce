import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The pictures on the phone, in the private folder of the app.
class PhotoFiles {
  PhotoFiles({Future<Directory> Function()? folder})
    : _base = folder ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _base;
  Future<Directory>? _ready;

  Future<Directory> _open() async =>
      Directory(p.join((await _base()).path, 'photos')).create(recursive: true);

  Future<File> file(String id) async => File(p.join((await (_ready ??= _open())).path, '$id.jpg'));

  Future<Uint8List?> read(String id) async {
    final File f = await file(id);
    return f.existsSync() ? f.readAsBytes() : null;
  }

  Future<void> remove(String id) async {
    final File f = await file(id);
    if (f.existsSync()) {
      await f.delete();
    }
  }

  /// Writes beside it first, so that a half picture is never used.
  Future<void> write(String id, Uint8List bytes) async {
    final File f = await file(id);
    final File part = File('${f.path}.part');
    await part.writeAsBytes(bytes, flush: true);
    await part.rename(f.path);
  }
}
