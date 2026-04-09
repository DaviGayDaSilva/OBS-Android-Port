import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Local storage for saving scenes and settings
class LocalStorage {
  static final LocalStorage _instance = LocalStorage._internal();
  factory LocalStorage() => _instance;
  LocalStorage._internal();

  String? _basePath;

  Future<void> initialize() async {
    final directory = await getApplicationDocumentsDirectory();
    _basePath = '${directory.path}/OBSMobile';
    
    final obsDir = Directory(_basePath!);
    if (!await obsDir.exists()) {
      await obsDir.create(recursive: true);
    }
  }

  Future<String> saveSceneData(String data, String filename) async {
    if (_basePath == null) await initialize();
    
    final file = File('$_basePath/$filename');
    await file.writeAsString(data);
    return file.path;
  }

  Future<String?> loadSceneData(String filename) async {
    if (_basePath == null) await initialize();
    
    final file = File('$_basePath/$filename');
    if (await file.exists()) {
      return await file.readAsString();
    }
    return null;
  }

  Future<List<String>> listSavedScenes() async {
    if (_basePath == null) await initialize();
    
    final dir = Directory(_basePath!);
    if (!await dir.exists()) return [];
    
    final files = await dir.list().toList();
    return files
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .map((f) => f.path.split('/').last)
        .toList();
  }

  Future<void> deleteSceneData(String filename) async {
    if (_basePath == null) await initialize();
    
    final file = File('$_basePath/$filename');
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<String> getRecordingsPath() async {
    if (_basePath == null) await initialize();
    
    final recordingsDir = Directory('$_basePath/recordings');
    if (!await recordingsDir.exists()) {
      await recordingsDir.create(recursive: true);
    }
    return recordingsDir.path;
  }

  Future<String> getScreenshotsPath() async {
    if (_basePath == null) await initialize();
    
    final screenshotsDir = Directory('$_basePath/screenshots');
    if (!await screenshotsDir.exists()) {
      await screenshotsDir.create(recursive: true);
    }
    return screenshotsDir.path;
  }

  Future<void> clearCache() async {
    if (_basePath == null) await initialize();
    
    final cacheDir = Directory('$_basePath/cache');
    if (await cacheDir.exists()) {
      await cacheDir.delete(recursive: true);
    }
  }
}