
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class DistributedAd {
  final String id;
  final String type;
  final String fileName;
  final String localPath;
  final List<String> placements;

  const DistributedAd({
    required this.id,
    required this.type,
    required this.fileName,
    required this.localPath,
    required this.placements,
  });

  bool get isImage => type == 'image';
  bool get isVideo => type == 'video';

  bool appearsIn(String placement) =>
      placements.contains(placement);
}

class AdDistributionService {
  static const String manifestUrl =
      'https://raw.githubusercontent.com/arsamfattahi7141-prog/last-move/main/ads/manifest.json';

  static const String _cacheFolder = 'published_ads_cache';
  static const int _maxFileBytes = 50 * 1024 * 1024;

  final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 15);

  Future<List<DistributedAd>> loadCachedAds() async {
    final directory = await _cacheDirectory();
    final manifestFile = File('${directory.path}/cache.json');

    if (!await manifestFile.exists()) return [];

    try {
      final decoded = jsonDecode(
        await manifestFile.readAsString(),
      );

      if (decoded is! List) return [];

      final ads = <DistributedAd>[];

      for (final item in decoded) {
        if (item is! Map<String, dynamic>) continue;

        final id = item['id'];
        final type = item['type'];
        final fileName = item['fileName'];
        final placements = item['placements'];

        if (id is! String ||
            type is! String ||
            fileName is! String ||
            placements is! List) {
          continue;
        }

        final path = '${directory.path}/$fileName';

        if (!await File(path).exists()) continue;

        ads.add(
          DistributedAd(
            id: id,
            type: type,
            fileName: fileName,
            localPath: path,
            placements: placements.whereType<String>().toList(),
          ),
        );
      }

      return ads;
    } catch (_) {
      return [];
    }
  }

  Future<List<DistributedAd>> sync() async {
    final manifest = await _downloadManifest();
    final directory = await _cacheDirectory();

    final rawAds = manifest['ads'];

    if (rawAds is! List) {
      throw const FormatException('Invalid ads list.');
    }

    final activeAds = <Map<String, dynamic>>[];
    final result = <DistributedAd>[];
    final retainedFiles = <String>{'cache.json'};
    final usedIds = <String>{};

    for (final item in rawAds) {
      if (item is! Map<String, dynamic>) continue;
      if (item['enabled'] != true) continue;

      final id = item['id'];
      final type = item['type'];
      final fileName = item['fileName'];
      final url = item['url'];
      final placements = item['placements'];

      if (id is! String ||
          id.isEmpty ||
          type is! String ||
          fileName is! String ||
          url is! String ||
          placements is! List) {
        continue;
      }

      if (!usedIds.add(id)) {
        throw const FormatException('Duplicate ad id.');
      }

      if (type != 'image' && type != 'video') continue;

      if (!_isSafeFileName(fileName)) continue;
      if (!_isAllowedUrl(url)) continue;

      final cleanPlacements = placements
          .whereType<String>()
          .where((value) => const {
                'menu',
                'shop',
                'records',
                'game_over',
              }.contains(value))
          .toList();

      if (cleanPlacements.isEmpty) continue;

      final destination = File('${directory.path}/$fileName');

      if (!await destination.exists()) {
        await _downloadFile(url, destination);
      }

      retainedFiles.add(fileName);

      activeAds.add({
        'id': id,
        'type': type,
        'fileName': fileName,
        'placements': cleanPlacements,
      });

      result.add(
        DistributedAd(
          id: id,
          type: type,
          fileName: fileName,
          localPath: destination.path,
          placements: cleanPlacements,
        ),
      );
    }

    final cacheFile = File('${directory.path}/cache.json');
    await cacheFile.writeAsString(jsonEncode(activeAds));

    await for (final entity in directory.list()) {
      if (entity is File &&
          !retainedFiles.contains(entity.uri.pathSegments.last)) {
        await entity.delete();
      }
    }

    return result;
  }

  Future<Map<String, dynamic>> _downloadManifest() async {
    final uri = Uri.parse(manifestUrl);
    final request = await _client.getUrl(uri).timeout(
      const Duration(seconds: 15),
    );

    final response = await request.close().timeout(
      const Duration(seconds: 20),
    );

    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      throw HttpException(
        'Manifest request failed: ${response.statusCode}',
      );
    }

    final body = await response.transform(utf8.decoder).join();

    final decoded = jsonDecode(body);

    if (decoded is! Map<String, dynamic> ||
        decoded['schemaVersion'] != 1) {
      throw const FormatException('Invalid manifest format.');
    }

    return decoded;
  }

  Future<void> _downloadFile(
    String url,
    File destination,
  ) async {
    final request = await _client.getUrl(Uri.parse(url)).timeout(
      const Duration(seconds: 15),
    );

    final response = await request.close().timeout(
      const Duration(seconds: 30),
    );

    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      throw HttpException(
        'Ad download failed: ${response.statusCode}',
      );
    }

    if (response.contentLength > _maxFileBytes) {
      await response.drain<void>();
      throw const FormatException('Ad file is too large.');
    }

    final bytes = await response.fold<List<int>>(
      <int>[],
      (previous, chunk) {
        previous.addAll(chunk);

        if (previous.length > _maxFileBytes) {
          throw const FormatException('Ad file is too large.');
        }

        return previous;
      },
    );

    await destination.writeAsBytes(bytes, flush: true);
  }

  bool _isSafeFileName(String name) {
    return name.isNotEmpty &&
        name != '.' &&
        name != '..' &&
        !name.contains('/') &&
        !name.contains('\\') &&
        !name.contains('..');
  }

  bool _isAllowedUrl(String value) {
    final uri = Uri.tryParse(value);

    return uri != null &&
        uri.scheme == 'https' &&
        uri.host == 'raw.githubusercontent.com';
  }

  Future<Directory> _cacheDirectory() async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final directory = Directory(
      '${appDirectory.path}/$_cacheFolder',
    );

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    return directory;
  }

  void dispose() {
    _client.close(force: true);
  }
}
