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

    final assetList = _backupFolder?.listSync(recursive: true) ?? [];

    final assetFiles = assetList.whereType<File>().toList();
    final imageList = assetFiles.where((file) => file.isImage()).toList();

    if (imageList.isEmpty) {
      logSuccess(
          'No assets found in the backup directory ${command.backupPath}.');
      exit(0);
    }

    var keptInBackupCount = 0;
    for (var assetFile in imageList) {
      
      final relativePath =
          fileSystem.path.relative(assetFile.path, from: _backupFolder!.path);
      final destinationPath =
          fileSystem.path.join(_assetsFolder!.path, relativePath);

      if (fileSystem.typeSync(destinationPath, followLinks: false) !=
          FileSystemEntityType.notFound) {
        logWarning('$destinationPath already exists, $relativePath was not '
            'restored and is kept in ${command.backupPath}.');
        keptInBackupCount++;
        continue;
      }

      final result = await copyAssetFileToFolder(assetFile, destinationPath);
      if (result) {
        logSuccess('$relativePath restored to $destinationPath.');
      } else {
        logError(
            'Error while restoring $relativePath, the backup file was kept.');
        exit(1);
      }
    }

    if (keptInBackupCount > 0) {
      logWarning('$keptInBackupCount asset(s) were not restored because of '
          'conflicts and are kept in ${command.backupPath}.');
      exit(1);
    }
  }

  Future<bool> copyAssetFileToFolder(File asset, String destinationPath) async {
    try {
      final destination = fileSystem.file(destinationPath);
      await destination.parent.create(recursive: true);
      await asset.copy(destination.path);
      
      await asset.delete();
      return true;
    } on FileSystemException {
      return false;
    }
  }
}
