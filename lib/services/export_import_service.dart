import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/task_models.dart';

class ExportImportService {
  /// Exports [data] as a JSON file the user picks a location for.
  /// Returns true on success, false if the user cancelled or an error occurred.
  Future<bool> exportData(AppData data) async {
    try {
      final jsonStr = const JsonEncoder.withIndent('  ').convert(data.toJson());
      final bytes = Uint8List.fromList(utf8.encode(jsonStr));
      final fileName =
          'todo_backup_${DateTime.now().millisecondsSinceEpoch}.json';

      final outputPath = await FilePicker.saveFile(
        dialogTitle: 'Export To Do data',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: bytes,
      );

      if (outputPath == null) return false;

      // On desktop platforms `bytes` is not always written automatically,
      // so make sure the file actually contains our data.
      if (!kIsWeb) {
        final file = File(outputPath);
        final needsWrite =
            !(await file.exists()) || (await file.length()) == 0;
        if (needsWrite) {
          await file.writeAsBytes(bytes);
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Lets the user pick a previously exported JSON file and parses it.
  /// Returns null if the user cancelled or the file could not be read/parsed.
  Future<AppData?> importData() async {
    try {
      final result = await FilePicker.pickFiles(
        dialogTitle: 'Import To Do data',
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return null;

      final picked = result.files.single;
      String content;
      if (picked.bytes != null) {
        content = utf8.decode(picked.bytes!);
      } else if (picked.path != null) {
        content = await File(picked.path!).readAsString();
      } else {
        return null;
      }

      final jsonMap = jsonDecode(content) as Map<String, dynamic>;
      return AppData.fromJson(jsonMap);
    } catch (_) {
      return null;
    }
  }
}
