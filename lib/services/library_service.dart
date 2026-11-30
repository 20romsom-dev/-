import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/library_catalog.dart';
import '../models/audio_models.dart';

class LibraryService extends ChangeNotifier {
  static const _prefsPreloadDone = 'preload_v1_done';
  static const _prefsFavorites = 'favorite_track_ids';
  static const _prefsCustomTracks = 'custom_tracks_v1';

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(minutes: 5),
      headers: {'User-Agent': 'WatarSakeena/1.0'},
    ),
  );

  late Directory _offlineRootDir;
  bool _initialized = false;
  bool _isPreloading = true;
  double _preloadProgress = 0.0;
  String _preloadStatus = 'جاري تهيئة تطبيق وتر وسكينة...';

  final Map<String, String> _offlinePathByTrackId = {};
  final Map<String, double> _downloadProgress = {};
  final Set<String> _favoriteIds = {};
  final List<AudioTrack> _customTracks = [];
  int _totalOfflineBytes = 0;

  bool get isInitialized => _initialized;
  bool get isPreloading => _isPreloading;
  double get preloadProgress => _preloadProgress;
  String get preloadStatus => _preloadStatus;
  int get totalOfflineBytes => _totalOfflineBytes;
  Set<String> get favoriteIds => _favoriteIds;

  double? getDownloadProgress(String trackId) => _downloadProgress[trackId];
  bool isDownloading(String trackId) => _downloadProgress.containsKey(trackId);
  bool isFavorite(String trackId) => _favoriteIds.contains(trackId);

  Future<void> init() async {
    if (_initialized) return;
    final docsDir = await getApplicationDocumentsDirectory();
    _offlineRootDir = Directory(p.join(docsDir.path, 'offline_audio'));
    if (!await _offlineRootDir.exists()) {
      await _offlineRootDir.create(recursive: true);
    }

    final prefs = await SharedPreferences.getInstance();
    final savedFavs = prefs.getStringList(_prefsFavorites) ?? [];
    _favoriteIds.addAll(savedFavs);

    final savedCustom = prefs.getString(_prefsCustomTracks);
    if (savedCustom != null && savedCustom.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedCustom) as List<dynamic>;
        for (final item in decoded) {
          _customTracks.add(AudioTrack.fromJson(item as Map<String, dynamic>));
        }
      } catch (_) {}
    }

    final alreadyPreloaded = prefs.getBool(_prefsPreloadDone) ?? false;
    if (!alreadyPreloaded) {
      await _extractBundledPreloadPack();
      await prefs.setBool(_prefsPreloadDone, true);
    } else {
      _preloadProgress = 1.0;
      _preloadStatus = 'المكتبة الأوفلاين جاهزة';
    }

    await _scanOfflineFiles();
    _isPreloading = false;
    _initialized = true;
    notifyListeners();
  }

  Future<void> _extractBundledPreloadPack() async {
    File? tempZip;
    try {
      _preloadStatus = 'جاري فك ضغط الباقة الأوفلاين المدمجة (206 ملف أوفلاين)...';
      _preloadProgress = 0.05;
      notifyListeners();

      final tempDir = await getTemporaryDirectory();
      tempZip = File(p.join(tempDir.path, 'preload_starter.zip'));
      final byteData =
          await rootBundle.load('assets/preload/offline_starter_pack.zip');
      await tempZip.writeAsBytes(
        byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
        flush: true,
      );

      final inputStream = InputFileStream(tempZip.path);
      final archive = ZipDecoder().decodeStream(inputStream);

      final audioEntries =
          archive.files.where((f) => f.isFile && _isAudioFile(f.name)).toList();
      final total = audioEntries.isEmpty ? 1 : audioEntries.length;

      for (int i = 0; i < audioEntries.length; i++) {
        final file = audioEntries[i];
        final outPath = p.join(_offlineRootDir.path, file.name);
        final outFile = File(outPath);
        await outFile.parent.create(recursive: true);
        final outStream = OutputFileStream(outPath);
        file.writeContent(outStream);
        await outStream.close();

        _preloadProgress = 0.10 + (0.90 * ((i + 1) / total));
        _preloadStatus = 'تم تجهيز ${i + 1} من $total تلاوة أوفلاين...';
        notifyListeners();
      }
      await inputStream.close();
      _preloadProgress = 1.0;
      _preloadStatus = 'تم تجهيز المكتبة الأوفلاين بنجاح!';
      notifyListeners();
    } catch (e) {
      _preloadStatus = 'تعذر فك ضغط الباقة المدمجة: $e';
      _preloadProgress = 1.0;
      notifyListeners();
    } finally {
      if (tempZip != null && await tempZip.exists()) {
        await tempZip.delete();
      }
    }
  }

  Future<void> _scanOfflineFiles() async {
    _offlinePathByTrackId.clear();
    int totalBytes = 0;

    if (await _offlineRootDir.exists()) {
      await for (final entity in _offlineRootDir.list(recursive: true)) {
        if (entity is File && _isAudioFile(entity.path)) {
          final stat = await entity.stat();
          totalBytes += stat.size;
          final rel = p.relative(entity.path, from: _offlineRootDir.path);
          final parts = p.split(rel);
          if (parts.length >= 2) {
            final folderId = parts[0];
            final baseName = p.basenameWithoutExtension(parts.last);
            final trackId = '${folderId}_$baseName';
            _offlinePathByTrackId[trackId] = entity.path;
          }
        }
      }
    }

    // Verify custom tracks still exist locally if they had a localPath
    for (int i = 0; i < _customTracks.length; i++) {
      final t = _customTracks[i];
      if (t.localPath != null && File(t.localPath!).existsSync()) {
        _offlinePathByTrackId[t.id] = t.localPath!;
      }
    }

    _totalOfflineBytes = totalBytes;
  }

  List<AudioTrack> getTracksForFolder(String folderId) {
    final folder = LibraryCatalog.findById(folderId);
    final List<AudioTrack> result = [];

    // Put user-imported / custom tracks for this folder first!
    for (final ct in _customTracks.where((t) => t.folderId == folderId)) {
      final offline = _offlinePathByTrackId[ct.id] ??
          (ct.localPath != null && File(ct.localPath!).existsSync()
              ? ct.localPath
              : null);
      result.add(ct.copyWith(localPath: offline));
    }

    if (folder != null) {
      for (final dt in folder.defaultTracks) {
        final offline = _offlinePathByTrackId[dt.id];
        result.add(dt.copyWith(localPath: offline));
      }
    }

    // Sort offline tracks to top if folder is non-Quran or keep natural surah order for Quran
    if (folder != null && folder.category != MediaCategory.quran) {
      result.sort((a, b) {
        if (a.hasOfflineFile && !b.hasOfflineFile) return -1;
        if (!a.hasOfflineFile && b.hasOfflineFile) return 1;
        return 0;
      });
    }
    return result;
  }

  List<AudioTrack> getAllOfflineTracks() {
    final List<AudioTrack> tracks = [];
    for (final folder in LibraryCatalog.allFolders) {
      for (final t in getTracksForFolder(folder.id)) {
        if (t.hasOfflineFile) {
          tracks.add(t);
        }
      }
    }
    return tracks;
  }

  List<AudioTrack> getFavoriteTracks() {
    final List<AudioTrack> tracks = [];
    for (final folder in LibraryCatalog.allFolders) {
      for (final t in getTracksForFolder(folder.id)) {
        if (_favoriteIds.contains(t.id)) {
          tracks.add(t);
        }
      }
    }
    return tracks;
  }

  int getOfflineCountForFolder(String folderId) {
    return getTracksForFolder(folderId).where((t) => t.hasOfflineFile).length;
  }

  Future<void> toggleFavorite(String trackId) async {
    if (_favoriteIds.contains(trackId)) {
      _favoriteIds.remove(trackId);
    } else {
      _favoriteIds.add(trackId);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsFavorites, _favoriteIds.toList());
  }

  Future<bool> downloadTrack(AudioTrack track) async {
    if (!track.hasOnlineSource) return false;
    if (_downloadProgress.containsKey(track.id)) return false;

    final folderDir = Directory(p.join(_offlineRootDir.path, track.folderId));
    if (!await folderDir.exists()) {
      await folderDir.create(recursive: true);
    }

    final fileKey = track.id.startsWith('${track.folderId}_')
        ? track.id.substring(track.folderId.length + 1)
        : track.id;
    final savePath = p.join(folderDir.path, '$fileKey.mp3');

    _downloadProgress[track.id] = 0.01;
    notifyListeners();

    try {
      await _dio.download(
        track.onlineUrl!,
        savePath,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            _downloadProgress[track.id] = (received / total).clamp(0.01, 0.99);
            notifyListeners();
          }
        },
      );

      _downloadProgress.remove(track.id);
      _offlinePathByTrackId[track.id] = savePath;
      await _scanOfflineFiles();
      notifyListeners();
      return true;
    } catch (_) {
      _downloadProgress.remove(track.id);
      final partial = File(savePath);
      if (await partial.exists()) {
        await partial.delete();
      }
      notifyListeners();
      return false;
    }
  }

  Future<int> downloadFolderBatch(String folderId, {int maxCount = 15}) async {
    final tracks = getTracksForFolder(folderId)
        .where((t) => !t.hasOfflineFile && t.hasOnlineSource)
        .take(maxCount)
        .toList();
    int success = 0;
    for (final t in tracks) {
      final ok = await downloadTrack(t);
      if (ok) success++;
    }
    return success;
  }

  Future<void> deleteOfflineTrack(AudioTrack track) async {
    final path = track.localPath ?? _offlinePathByTrackId[track.id];
    if (path != null) {
      final f = File(path);
      if (await f.exists()) {
        await f.delete();
      }
    }
    _offlinePathByTrackId.remove(track.id);
    if (track.isUserImported) {
      _customTracks.removeWhere((t) => t.id == track.id);
      await _saveCustomTracks();
    }
    await _scanOfflineFiles();
    notifyListeners();
  }

  /// Import one or more audio files (MP3/M4A/WAV/OGG/AAC) into a specific folder.
  Future<int> importLocalAudioFiles(String targetFolderId) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['mp3', 'm4a', 'wav', 'ogg', 'aac', 'flac'],
    );
    if (result == null || result.files.isEmpty) return 0;

    final folder = LibraryCatalog.findById(targetFolderId);
    final folderDir = Directory(p.join(_offlineRootDir.path, targetFolderId));
    await folderDir.create(recursive: true);

    int imported = 0;
    for (final pf in result.files) {
      if (pf.path == null) continue;
      final src = File(pf.path!);
      if (!await src.exists()) continue;

      final safeName = p.basename(pf.name);
      final uniqueKey =
          'imp_${DateTime.now().millisecondsSinceEpoch}_$imported';
      final ext = p.extension(safeName).isEmpty ? '.mp3' : p.extension(safeName);
      final destPath = p.join(folderDir.path, '$uniqueKey$ext');
      await src.copy(destPath);

      final track = AudioTrack(
        id: '${targetFolderId}_$uniqueKey',
        folderId: targetFolderId,
        title: p.basenameWithoutExtension(safeName).replaceAll('_', ' '),
        artist: folder?.name ?? 'ملف محلي',
        category: folder?.category ?? MediaCategory.songs,
        localPath: destPath,
        subtitle: 'ملف أوفلاين مستورد',
        isUserImported: true,
      );
      _customTracks.insert(0, track);
      _offlinePathByTrackId[track.id] = destPath;
      imported++;
    }

    if (imported > 0) {
      await _saveCustomTracks();
      await _scanOfflineFiles();
      notifyListeners();
    }
    return imported;
  }

  /// Import a compressed .ZIP pack. If [targetFolderId] is null, uses Smart Auto-Sort
  /// to match subfolder/file names to the 19 folders automatically!
  Future<int> importZipPack({String? targetFolderId}) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['zip'],
    );
    if (result == null || result.files.isEmpty || result.files.first.path == null) {
      return 0;
    }

    final zipFile = File(result.files.first.path!);
    return _extractZipFileToLibrary(zipFile, targetFolderId: targetFolderId);
  }

  Future<int> _extractZipFileToLibrary(
    File zipFile, {
    String? targetFolderId,
  }) async {
    final bytes = await zipFile.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    int imported = 0;
    for (final entry in archive.files) {
      if (!entry.isFile || !_isAudioFile(entry.name)) continue;

      // Determine destination folder
      String folderId = targetFolderId ?? 'islamic_variety';
      if (targetFolderId == null) {
        final matched = LibraryCatalog.matchFolderByText(entry.name);
        if (matched != null) {
          folderId = matched.id;
        }
      }

      final folder = LibraryCatalog.findById(folderId);
      final folderDir = Directory(p.join(_offlineRootDir.path, folderId));
      await folderDir.create(recursive: true);

      final baseName = p.basename(entry.name);
      final ext = p.extension(baseName).isEmpty ? '.mp3' : p.extension(baseName);
      final uniqueKey =
          'zip_${DateTime.now().millisecondsSinceEpoch}_$imported';
      final destPath = p.join(folderDir.path, '$uniqueKey$ext');
      await File(destPath).writeAsBytes(entry.content as List<int>, flush: true);

      final track = AudioTrack(
        id: '${folderId}_$uniqueKey',
        folderId: folderId,
        title: p.basenameWithoutExtension(baseName).replaceAll('_', ' '),
        artist: folder?.name ?? 'ملف مضغوط',
        category: folder?.category ?? MediaCategory.songs,
        localPath: destPath,
        subtitle: 'مستورد من ملف مضغوط ZIP (أوفلاين)',
        isUserImported: true,
      );
      _customTracks.insert(0, track);
      _offlinePathByTrackId[track.id] = destPath;
      imported++;
    }

    if (imported > 0) {
      await _saveCustomTracks();
      await _scanOfflineFiles();
      notifyListeners();
    }
    return imported;
  }

  /// Import from an online URL: supports direct .mp3/.m4a, .zip offline pack, or .json playlist.
  Future<String> importFromUrl({
    required String url,
    required String targetFolderId,
    String? customTitle,
    bool downloadImmediately = true,
  }) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return 'الرابط فارغ';
    final lower = trimmed.toLowerCase();
    final folder = LibraryCatalog.findById(targetFolderId);

    try {
      if (lower.endsWith('.zip')) {
        final tempDir = await getTemporaryDirectory();
        final tempZip = File(
          p.join(tempDir.path, 'pack_${DateTime.now().millisecondsSinceEpoch}.zip'),
        );
        await _dio.download(trimmed, tempZip.path);
        final count = await _extractZipFileToLibrary(
          tempZip,
          targetFolderId: targetFolderId,
        );
        if (await tempZip.exists()) await tempZip.delete();
        return 'تم تحميل وفك ضغط $count ملف صوتي أوفلاين بنجاح!';
      } else if (lower.endsWith('.json')) {
        final resp = await _dio.get<dynamic>(trimmed);
        final data = resp.data is String ? jsonDecode(resp.data as String) : resp.data;
        final List<dynamic> list = data is List
            ? data
            : (data is Map && data['tracks'] is List
                ? data['tracks'] as List<dynamic>
                : []);
        int added = 0;
        for (final item in list) {
          if (item is Map && item['url'] != null) {
            final tUrl = item['url'].toString();
            final tTitle = (item['title'] ?? 'مقطع صوتي ${added + 1}').toString();
            final uniqueKey =
                'pl_${DateTime.now().millisecondsSinceEpoch}_$added';
            final track = AudioTrack(
              id: '${targetFolderId}_$uniqueKey',
              folderId: targetFolderId,
              title: tTitle,
              artist: (item['artist'] ?? folder?.name ?? 'بلايليست أونلاين').toString(),
              category: folder?.category ?? MediaCategory.songs,
              onlineUrl: tUrl,
              subtitle: 'من بلايليست أونلاين',
              isUserImported: true,
            );
            _customTracks.insert(0, track);
            added++;
          }
        }
        await _saveCustomTracks();
        notifyListeners();
        return 'تمت إضافة $added مقطع من البلايليست الأونلاين!';
      } else {
        final uniqueKey = 'url_${DateTime.now().millisecondsSinceEpoch}';
        final title = (customTitle != null && customTitle.trim().isNotEmpty)
            ? customTitle.trim()
            : p.basenameWithoutExtension(Uri.tryParse(trimmed)?.path ?? 'مقطع صوتي');
        final track = AudioTrack(
          id: '${targetFolderId}_$uniqueKey',
          folderId: targetFolderId,
          title: title.isEmpty ? 'مقطع صوتي جديد' : title,
          artist: folder?.name ?? 'رابط مباشر',
          category: folder?.category ?? MediaCategory.songs,
          onlineUrl: trimmed,
          subtitle: 'مضاف عبر رابط مباشر',
          isUserImported: true,
        );
        _customTracks.insert(0, track);
        await _saveCustomTracks();
        notifyListeners();

        if (downloadImmediately) {
          final ok = await downloadTrack(track);
          return ok
              ? 'تمت الإضافة والتحميل أوفلاين بنجاح!'
              : 'تمت إضافة الرابط للتشغيل أونلاين (تعذر الحفظ أوفلاين).';
        }
        return 'تمت إضافة الرابط بنجاح!';
      }
    } catch (e) {
      return 'حدث خطأ أثناء التحميل: $e';
    }
  }

  Future<void> _saveCustomTracks() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_customTracks.map((t) => t.toJson()).toList());
    await prefs.setString(_prefsCustomTracks, encoded);
  }

  bool _isAudioFile(String filePath) {
    final ext = p.extension(filePath).toLowerCase();
    return ext == '.mp3' ||
        ext == '.m4a' ||
        ext == '.wav' ||
        ext == '.ogg' ||
        ext == '.aac' ||
        ext == '.flac';
  }

  String get formattedStorageSize {
    if (_totalOfflineBytes < 1024 * 1024) {
      return '${(_totalOfflineBytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(_totalOfflineBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
