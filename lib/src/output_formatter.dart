import 'dart:convert';
import 'dart:io';

import 'package:cleanbev/common/print_logger.dart';

class OutputFormatter {
  final String format;
  final bool backupMode;

  OutputFormatter(this.format, this.backupMode);

  void formatOutput(List<File> deletedAssets) {
    switch (format) {
      case 'json':
        logSuccess(jsonEncode(formatOutputAsMap(deletedAssets)));
        break;
      case 'text':
      default:
        logSuccess(formatOutputAsText(deletedAssets));
    }
  }

  Map<String, dynamic> formatOutputAsMap(List<File> deletedAssets) {
    if (backupMode) {
      return {
        'backed_up': deletedAssets
            .map((file) => {
                  "name": file.path.split('/').last,
                  "path": file.path,
                  "type": file.path.split('.').last,
                })
            .toList(),
        'total': deletedAssets.length,
      };
    }
    return {
      'deleted_assets': deletedAssets
          .map((file) => {
                "name": file.path.split('/').last,
                "path": file.path,
                "type": file.path.split('.').last,
              })
          .toList(),
      'total_deleted': deletedAssets.length,
    };
  }

  String formatOutputAsText(List<File> deletedAssets) {
    final buffer = StringBuffer();
    if (backupMode) {
      buffer.writeln('Backed Assets:');
    } else {
      buffer.writeln('Deleted Assets:');
    }
    for (var file in deletedAssets) {
      buffer.writeln('- ${file.path}');
    }
    if (backupMode) {
      buffer.writeln('Total: ${deletedAssets.length}');
    } else {
      buffer.writeln('Total Deleted: ${deletedAssets.length}');
    }

    return buffer.toString();
  }
}
