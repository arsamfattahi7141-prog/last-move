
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

  bool appearsIn(String placement) => placements.contains(placement);
}

class AdDistributionService {
  static const String manifestUrl =
      'https://raw.githubusercontent.com/arsamfattahi7141-prog/last-move/main/ads/manifest.json';

  static const String _cacheFolder = 'published_ads_cache';
  static const int _maxFileBytes = 50 * 1024 * 1024;
  static const Duration _syncInterval = Duration(minutes: 3);

  static Future<List<DistributedAd>>? _syncInProgress;
  static List<DistributedAd>? _memoryAds;
  static DateTime? _lastSuccessfulSync;

  final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 15);

  Future<List<DistributedAd>> loadCachedAds() async {
    final directory = await _cacheDirectory();
    final cacheFile = File('${directory.path}/cache.json');

    if (!await cacheFile.exists()) return [];

    try {
      final decoded = jsonDecode(await cacheFile.readAsString());

      final rawAds = decoded is List
          ? decoded
          : decoded is Map<String, dynamic>
              ? decoded['ads']
              : null;

      if (rawAds is! List) return [];

      final ads = <DistributedAd>[];

      for (final item in rawAds) {
        if (item is! Map<String, dynamic>) continue;

        final id = item['id'];
        final type = item['type'];
        final fileName = item['fileName'];
        final placements = item['placements'];

        if (id is! String ||
            type is! String ||
            fileName is! String ||
            placements is! List ||
            !_isSafeFileName(fileName)) {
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
    final now = DateTime.now();
    final lastSync = _lastSuccessfulSync;
    final memoryAds = _memoryAds;

    if (memoryAds != null &&
        lastSync != null &&
        now.difference(lastSync) < _syncInterval) {
      return List<DistributedAd>.of(memoryAds);
    }

    final runningSync = _syncInProgress;

    if (runningSync != null) {
      return List<DistributedAd>.of(await runningSync);
    }

    final future = _performSync();
    _syncInProgress = future;

    try {
      final ads = await future;

      _memoryAds = List<DistributedAd>.unmodifiable(ads);
      _lastSuccessfulSync = DateTime.now();

      return List<DistributedAd>.of(ads);
    } finally {
      if (identical(_syncInProgress, future)) {
        _syncInProgress = null;
      }
    }
  }

  Future<List<DistributedAd>> _performSync() async {
    final manifest = await _downloadManifest();
    final directory = await _cacheDirectory();

    final revision = manifest['revision'];

    if (revision is! int || revision < 0) {
      throw const FormatException('Invalid manifest revision.');
    }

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
          .where(
            (value) => const {
              'menu',
              'shop',
              'records',
              'game_over',
            }.contains(value),
          )
          .toSet()
          .toList();

      if (cleanPlacements.isEmpty) continue;

      // A new manifest revision gets a new local filename.
      // This prevents old media with the same original filename
      // from being reused after an update.
      final cachedFileName = 'r$revision-$fileName';
      final destination = File(
        '${directory.path}/$cachedFileName',
      );

      if (!await destination.exists()) {
        await _downloadFile(url, destination);
      }

      retainedFiles.add(cachedFileName);

      activeAds.add({
        'id': id,
        'type': type,
        'fileName': cachedFileName,
        'placements': cleanPlacements,
      });

      result.add(
        DistributedAd(
          id: id,
          type: type,
          fileName: cachedFileName,
          localPath: destination.path,
          placements: cleanPlacements,
        ),
      );
    }

    final cacheFile = File('${directory.path}/cache.json');

    await cacheFile.writeAsString(
      jsonEncode({
        'revision': revision,
        'ads': activeAds,
      }),
      flush: true,
    );

    // Remove files that are no longer referenced by the manifest.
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

    request.followRedirects = false;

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
    final uri = Uri.parse(url);

    if (!_isAllowedUrl(url)) {
      throw const FormatException('Untrusted ad URL.');
    }

    final request = await _client.getUrl(uri).timeout(
      const Duration(seconds: 15),
    );

    request.followRedirects = false;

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

    final temporaryFile = File('${destination.path}.part');

    try {
      final sink = temporaryFile.openWrite();
      var totalBytes = 0;

      await for (final chunk in response) {
        totalBytes += chunk.length;

        if (totalBytes > _maxFileBytes) {
          await sink.close();
          throw const FormatException('Ad file is too large.');
        }

        sink.add(chunk);
      }

      await sink.flush();
      await sink.close();

      if (await destination.exists()) {
        await destination.delete();
      }

      await temporaryFile.rename(destination.path);
    } catch (_) {
      if (await temporaryFile.exists()) {
        await temporaryFile.delete();
      }
      rethrow;
    }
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
        uri.host == 'raw.githubusercontent.com' &&
        uri.path.startsWith(
          '/arsamfattahi7141-prog/last-move/',
        );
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
