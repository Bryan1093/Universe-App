import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/models/explorer_progress.dart';

abstract class ProgressRepository {
  Future<ExplorerProgress> load();
  Future<void> save(ExplorerProgress progress);
}

class FileProgressRepository implements ProgressRepository {
  FileProgressRepository({
    Future<Directory> Function()? directoryProvider,
    this.fileName = 'astralis_progress_v1.json',
  }) : _directoryProvider =
            directoryProvider ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directoryProvider;
  final String fileName;

  Future<File?> _resolveFile() async {
    if (kIsWeb) return null;
    try {
      final dir = await _directoryProvider();
      return File('${dir.path}${Platform.pathSeparator}$fileName');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<ExplorerProgress> load() async {
    try {
      final file = await _resolveFile();
      if (file == null || !await file.exists()) {
        return ExplorerProgress.initial();
      }
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return ExplorerProgress.initial();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return ExplorerProgress.fromJson(decoded);
    } catch (_) {
      return ExplorerProgress.initial();
    }
  }

  @override
  Future<void> save(ExplorerProgress progress) async {
    try {
      final file = await _resolveFile();
      if (file == null) return;
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(jsonEncode(progress.toJson()), flush: true);
      if (await file.exists()) {
        await file.delete();
      }
      await tmp.rename(file.path);
    } catch (_) {
      // Ignore persistence errors safely.
    }
  }
}

class InMemoryProgressRepository implements ProgressRepository {
  ExplorerProgress _progress = ExplorerProgress.initial();

  @override
  Future<ExplorerProgress> load() async => _progress;

  @override
  Future<void> save(ExplorerProgress progress) async {
    _progress = progress;
  }
}
