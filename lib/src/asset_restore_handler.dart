import 'dart:io';

import 'package:cleanbev/common/extensions.dart';
import 'package:cleanbev/common/print_logger.dart';
import 'package:cleanbev/src/restore_command_parser.dart';
import 'package:file/local.dart';

class AssetRestoreHandler {
  final RestoreCommandParser command;

  AssetRestoreHandler(this.command);

  final fileSystem = LocalFileSystem();

  Directory? _backupFolder;
  Directory? _assetsFolder;

  void restoreAssets() async {
    _backupFolder = fileSystem.directory(command.backupPath);
    _assetsFolder = fileSystem.directory(command.assetsPath);

    if (_backupFolder == null || _backupFolder?.existsSync() == false) {
      logError('Backup directory not found: ${command.backupPath}');
      exit(1);
    }

    if (_assetsFolder == null || _assetsFolder?.existsSync() == false) {
      logError('Assets directory not found: ${command.assetsPath}');
      exit(1);
    }

    final assetList =
        fileSystem.directory(command.backupPath).listSync(recursive: true);
        
    final assetFiles = assetList.whereType<File>().toList();
    final imageList = assetFiles.where((file) => file.isImage()).toList();

    if (imageList.isEmpty) {
      logSuccess(
          'No assets found in the backup directory ${command.assetsPath}.');
      exit(0);
    }

    for (var assetFile in imageList) {
      final result = await copyAssetFileToFolder(assetFile);
      if (result) {
        logSuccess('${assetFile.fileName} restored to ${command.assetsPath}.');
      } else {
        logError('Error while restoring${assetFile.fileName}.');
        exit(1);
      }
    }
  }

  Future<bool> copyAssetFileToFolder(File asset) async {
    final assetName = asset.fileName;

    asset.copy("${_assetsFolder?.path}/$assetName");
    asset.deleteSync();
    return true;
  }
}
