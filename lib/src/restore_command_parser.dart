import 'package:args/args.dart';

/// The parsed arguments of the `restore` command.
class RestoreCommandParser {
  /// The backup folder path that holds the assets to restore.
  final String backupPath;

  /// The assets folder where the restored files will be moved.
  final String assetsPath;

  RestoreCommandParser({
    required this.backupPath,
    required this.assetsPath,
  });
}

/// Transforms `restore` command arguments into a [RestoreCommandParser] instance.
class RestoreArgTransform {
  /// The backup folder path that holds the assets to restore.
  static const _backupPathKey = 'backup-path';

  static const _assetPathKey = 'assets-path';

  final _restoreParser = ArgParser()
    ..addOption(
      _backupPathKey,
      help:
          'The path to the backup folder (created with --backup) that holds the assets to restore. Required.',
      mandatory: true,
    )
    ..addOption(_assetPathKey,
        help:
            'The assets folder where the restored files will be moved, by default it is set to "assets"',
        mandatory: false,
        defaultsTo: "assets");

  String get usage => _restoreParser.usage;

  ArgParser get parser => _restoreParser;

  RestoreCommandParser parse(List<String> args) =>
      fromArgResults(_restoreParser.parse(args));

  /// Builds a [RestoreCommandParser] from results already parsed by the
  /// `restore` command parser, e.g. `ArgResults.command` of the main parser.
  static RestoreCommandParser fromArgResults(ArgResults results) {
    final backupPath = results[_backupPathKey] as String?;
    final assetsPath = results[_assetPathKey] as String;

    if (backupPath == null || backupPath.isEmpty) {
      throw FormatException(
          'The --backup-path argument is required for the restore command.');
    }
    return RestoreCommandParser(backupPath: backupPath, assetsPath: assetsPath);
  }
}
