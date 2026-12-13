import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Helper terpusat untuk penyimpanan data internal berbasis file JSON
/// menggunakan package `path_provider` dan `dart:io` (`File`).
class LocalFileStorage {
  LocalFileStorage._();

  /// Override direktori untuk kebutuhan unit testing terisolasi.
  @visibleForTesting
  static Directory? directoryOverride;

  /// Fallback penyimpanan di memori khusus platform Web (karena dart:io File
  /// tidak tersedia di browser).
  static final Map<String, String> _webMemoryFallback = {};

  /// Mendapatkan direktori dokumen privat aplikasi.
  static Future<Directory> getDocumentsDirectory() async {
    if (directoryOverride != null) return directoryOverride!;
    return getApplicationDocumentsDirectory();
  }

  /// Mendapatkan instance [File] untuk [fileName] di direktori aplikasi.
  static Future<File> getFile(String fileName) async {
    final dir = await getDocumentsDirectory();
    final separator = dir.path.endsWith(Platform.pathSeparator)
        ? ''
        : Platform.pathSeparator;
    return File('${dir.path}$separator$fileName');
  }

  /// Mengembalikan path lengkap file internal untuk informasi/debugging.
  static Future<String> getFilePath(String fileName) async {
    if (kIsWeb) return 'web_local_memory://$fileName';
    final file = await getFile(fileName);
    return file.path;
  }

  /// Membaca isi file JSON mentah; mengembalikan `null` jika file belum ada.
  static Future<String?> _readRaw(String fileName) async {
    if (kIsWeb) return _webMemoryFallback[fileName];
    final file = await getFile(fileName);
    if (!file.existsSync()) return null;
    final content = file.readAsStringSync();
    return content.trim().isEmpty ? null : content;
  }

  /// Menulis isi string JSON ke file internal (membuat folder jika belum ada).
  static Future<void> _writeRaw(String fileName, String content) async {
    if (kIsWeb) {
      _webMemoryFallback[fileName] = content;
      return;
    }
    final file = await getFile(fileName);
    if (!file.parent.existsSync()) {
      file.parent.createSync(recursive: true);
    }
    file.writeAsStringSync(content, flush: true);
  }

  /// Membaca data berbentuk daftar objek JSON dari [fileName].
  static Future<List<Map<String, dynamic>>> readJsonList(
    String fileName,
  ) async {
    try {
      final raw = await _readRaw(fileName);
      if (raw == null) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Menyimpan daftar objek JSON ke [fileName].
  static Future<void> writeJsonList(
    String fileName,
    List<Map<String, dynamic>> data,
  ) async {
    final encoded = const JsonEncoder.withIndent('  ').convert(data);
    await _writeRaw(fileName, encoded);
  }

  /// Membaca data berbentuk objek JSON tunggal dari [fileName].
  static Future<Map<String, dynamic>?> readJsonMap(String fileName) async {
    try {
      final raw = await _readRaw(fileName);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return Map<String, dynamic>.from(decoded);
    } catch (_) {
      return null;
    }
  }

  /// Menyimpan objek JSON tunggal ke [fileName].
  static Future<void> writeJsonMap(
    String fileName,
    Map<String, dynamic> data,
  ) async {
    final encoded = const JsonEncoder.withIndent('  ').convert(data);
    await _writeRaw(fileName, encoded);
  }

  /// Menghapus file penyimpanan internal jika ada.
  static Future<void> deleteFile(String fileName) async {
    if (kIsWeb) {
      _webMemoryFallback.remove(fileName);
      return;
    }
    final file = await getFile(fileName);
    if (file.existsSync()) {
      file.deleteSync();
    }
  }
}
