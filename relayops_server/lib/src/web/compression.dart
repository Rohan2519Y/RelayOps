import 'dart:io';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

/// Compresses the web app's files with gzip for browsers that accept it. The
/// Flutter build is a few megabytes of JavaScript, so this is the biggest
/// part of the first load.
///
/// Each file is compressed once and kept in memory (the build is a fixed set
/// of files), keyed by its ETag so a new build is picked up.
Middleware gzipMiddleware() => (Handler next) {
  final packed = <String, Uint8List>{};
  return (Request req) async {
    final result = await next(req);
    if (result is! Response || result.statusCode != 200) return result;
    if (result.headers['content-encoding'] != null) return result;
    final accepts = req.headers['accept-encoding']?.join(',') ?? '';
    final path = req.url.path;
    final always = _alwaysPacked(path);
    if (!(always || accepts.contains('gzip')) || !_compressible(path)) {
      return result;
    }

    final etag = result.headers['etag']?.join();
    final key = '${req.url.path}|$etag';
    var bytes = etag == null ? null : packed[key];
    if (bytes == null) {
      final body = await result.body.read().fold<BytesBuilder>(
        BytesBuilder(copy: false),
        (all, chunk) {
          all.add(chunk);
          return all;
        },
      );
      bytes = Uint8List.fromList(
        (always ? zlib : gzip).encode(body.takeBytes()),
      );
      if (etag != null) packed[key] = bytes;
    }
    return result.copyWith(
      body: Body(bytes: bytes, bodyType: result.body.bodyType),
      headers: result.headers.transform((headers) {
        headers['content-encoding'] = [always ? 'deflate' : 'gzip'];
        headers['vary'] = ['Accept-Encoding'];
        // Pieces would be cut from the unpacked file. A CDN that is offered them
        // asks for large files that way, and then cannot keep a copy.
        headers.remove('accept-ranges');
      }),
    );
  };
};

const _skip = {'png', 'jpg', 'jpeg', 'webp', 'gif', 'ico', 'woff', 'woff2'};

/// Serverpod Cloud's proxy does not pass on what the browser accepts, unpacks
/// gzip on the way, and packs only text files again. So these are sent packed to
/// everyone, as deflate, which it leaves alone and every browser understands.
bool _alwaysPacked(String path) =>
    path.endsWith('.wasm') || path.endsWith('.ttf') || path.endsWith('.otf');

/// Images and fonts that are already compressed gain nothing.
bool _compressible(String path) {
  final name = path.split('/').last;
  final dot = name.lastIndexOf('.');
  return dot < 0 || !_skip.contains(name.substring(dot + 1).toLowerCase());
}
