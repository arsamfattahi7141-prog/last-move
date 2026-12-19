
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdMediaAsset {
  final String path;
  final String type;
  final String fileName;

  const AdMediaAsset({
    required this.path,
    required this.type,
    required this.fileName,
  });

  bool get isVideo => type == 'video';
  bool get isImage => type == 'image';

  Map<String, dynamic> toJson() => {
        'path': path,
        'type': type,
        'fileName': fileName,
      };

  factory AdMediaAsset.fromJson(Map<String, dynamic> json) {
    return AdMediaAsset(
      path: json['path'] as String,
      type: json['type'] as String,
      fileName: json['fileName'] as String,
    );
  }
}

class AdMediaService {
  static const String _storageKey = 'last_move_ad_media';
  static const String _folderName = 'advertisements';

  final ImagePicker _picker = ImagePicker();

  Future<AdMediaAsset?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_storageKey);

    if (saved == null) return null;

    try {
      final decoded = jsonDecode(saved);
      if (decoded is! Map<String, dynamic>) return null;

      final asset = AdMediaAsset.fromJson(decoded);
      if (!await File(asset.path).exists()) return null;

      return asset;
    } catch (error) {
      debugPrint('Ad media load error: $error');
      return null;
    }
  }

  Future<AdMediaAsset?> pickAndSave() async {
    try {
      final selected = await _picker.pickMedia(
        imageQuality: 90,
        maxWidth: 1920,
      );

      if (selected == null) return null;

      final extension = _extensionOf(selected.path);
      final isVideo = _isVideoExtension(extension);

      if (!isVideo && !_isImageExtension(extension)) {
        throw Exception('فرمت این فایل پشتیبانی نمی‌شود.');
      }

      final directory = await getApplicationDocumentsDirectory();
      final mediaDirectory = Directory(
        '${directory.path}/$_folderName',
      );

      if (!await mediaDirectory.exists()) {
        await mediaDirectory.create(recursive: true);
      }

      final fileName =
          'ad_${DateTime.now().microsecondsSinceEpoch}$extension';
      final destination = '${mediaDirectory.path}/$fileName';

      await File(selected.path).copy(destination);

      final asset = AdMediaAsset(
        path: destination,
        type: isVideo ? 'video' : 'image',
        fileName: fileName,
      );

      final preferences = await SharedPreferences.getInstance();
      final oldAsset = await load();

      final saved = await preferences.setString(
        _storageKey,
        jsonEncode(asset.toJson()),
      );

      if (!saved) {
        await File(destination).delete();
        throw Exception('ذخیره مشخصات فایل ناموفق بود.');
      }

      if (oldAsset != null && oldAsset.path != destination) {
        final oldFile = File(oldAsset.path);
        if (await oldFile.exists()) {
          await oldFile.delete();
        }
      }

      return asset;
    } catch (error) {
      debugPrint('Ad media selection error: $error');
      rethrow;
    }
  }

  Future<bool> delete() async {
    final preferences = await SharedPreferences.getInstance();
    final asset = await load();

    final removed = await preferences.remove(_storageKey);

    if (asset != null) {
      final file = File(asset.path);
      if (await file.exists()) {
        await file.delete();
      }
    }

    return removed;
  }

  String _extensionOf(String path) {
    final name = path.split('/').last;
    final dotIndex = name.lastIndexOf('.');
    if (dotIndex < 0) return '';
    return name.substring(dotIndex).toLowerCase();
  }

  bool _isVideoExtension(String extension) {
    return const {
      '.mp4',
      '.mov',
      '.m4v',
      '.webm',
      '.3gp',
    }.contains(extension);
  }

  bool _isImageExtension(String extension) {
    return const {
      '.jpg',
      '.jpeg',
      '.png',
      '.webp',
      '.gif',
      '.heic',
    }.contains(extension);
  }
}
