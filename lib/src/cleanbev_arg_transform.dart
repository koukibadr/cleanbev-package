import 'package:args/args.dart';
import 'package:cleanbev/src/restore_command_parser.dart';

class CleanbevArgResults {
  /// The folder assets path that will be used for asset usage check.
  final String assetsPath;

  /// flag that indicate to accept all deletions, by default it's false.
  final bool acceptAll;

  /// a dry run flag indicate that the command results are only for checks
  /// no deletions are made with this flag
  final bool dryRun;

  /// the show help flag to show cleanbev command documentation and arguments
  final bool showHelp;

  /// the argument to show cleanbev version
  final bool showVersion;

  /// a string arg that indicate the output format, by default it's text
  /// takes, Text or JSON
  final String outputFormat;

  ///
  final String? backupFolder;

  /// The parsed `restore` command arguments, null when the command is not used.
  final RestoreCommandParser? restoreCommand;

  CleanbevArgResults({
    required this.assetsPath,
    required this.acceptAll,
    required this.dryRun,
    required this.showHelp,
    required this.showVersion,
    required this.outputFormat,
    this.backupFolder,
    this.restoreCommand,
  });
}

/// Transforms command-line arguments into a [CleanbevArgResults] instance.
class CleanbevArgTransform {
  /// The folder assets path that will be used for asset usage check.
  static const _assetPathKey = 'assets-path';

  /// flag that indicate to accept all deletions, by default it's false.
  static const _acceptAllKey = 'accept-all';

  /// a dry run flag indicate that the command results are only for checks
  /// no deletions are made with this flag
  static const _helpKey = 'help';

  /// the show help flag to show cleanbev command documentation and arguments
  static const _dryRunKey = 'dry-run';

  /// the argument to show cleanbev version

  static const _outputFormatKey = 'output-format';

  /// a string arg that indicate the output format, by default it's text
  /// takes, Text or JSON
  static const _versionKey = 'version';

  /// Folder path that will store all unused assets.
  /// Instead of deletion, backup offers a safer deletion process.
  /// By default it's null if you use this argument you need to provide the folder name or path
  static const _backupFolder = 'backup';

  static const _restoreCommand = 'restore';

  final _parser = ArgParser()
    ..addCommand(_restoreCommand, RestoreArgTransform().parser)
    ..addFlag(
      _helpKey,
      abbr: 'h',
      help: 'Print this usage information.',
      negatable: false,
    )
    ..addFlag(
      _versionKey,
      abbr: 'v',
      help: 'Print the version information.',
      negatable: false,
    )
    ..addFlag(
      _acceptAllKey,
      abbr: 'a',
      help:
          'Accept all assets without confirmation, including those that are not used in the project. Use with caution.',
      defaultsTo: false,
    )
    ..addFlag(
      _dryRunKey,
      help:
          'Perform a dry run without making any changes to the file system and print the assets that would be deleted.',
      defaultsTo: false,
    )
    ..addOption(
      _assetPathKey,
      help:
          'The path to the assets directory. Defaults to "assets". If the directory does not exist, an exception will be thrown.',
      mandatory: false,
      defaultsTo: 'assets',
    )
    ..addOption(
      _outputFormatKey,
      abbr: 'o',
      help:
          'Specify the output format for the results. Can be used multiple times to specify multiple formats. Supported formats: json, yaml, text. Defaults to text.',
      allowed: ['json', 'text'],
      defaultsTo: 'text',
    )
    ..addOption(
      _backupFolder,
      help:
          """Folder path that will store all unused assets. Instead of deletion, 
            backup offers a safer deletion process. 
            By default it's null if you use this argument you need to provide the folder name or path""",
      mandatory: false,
    );

  String get usage => _parser.usage;

  CleanbevArgResults parse(List<String> args) {
    final rawResults = _parser.parse(args);
    // Check help flag first before validating other arguments
    if (rawResults[_helpKey] as bool) {
      return CleanbevArgResults(
          assetsPath: '',
          acceptAll: false,
          dryRun: false,
          showHelp: true,
          outputFormat: 'text',
          showVersion: false);
    } else if (rawResults[_versionKey] as bool) {
      return CleanbevArgResults(
          assetsPath: '',
          acceptAll: false,
          dryRun: false,
          showHelp: false,
          outputFormat: 'text',
          showVersion: true);
    }
    if (rawResults[_assetPathKey] == null) {
      throw FormatException('The --assets-path argument is required.');
    }
    final command = rawResults.command;
    final restoreCommand = command != null && command.name == _restoreCommand
        ? RestoreArgTransform.fromArgResults(command)
        : null;
    return CleanbevArgResults(
      assetsPath: rawResults[_assetPathKey] as String,
      acceptAll: rawResults[_acceptAllKey] as bool,
      dryRun: rawResults[_dryRunKey] as bool,
      showHelp: false,
      outputFormat: rawResults[_outputFormatKey] as String,
      showVersion: false,
      backupFolder: rawResults[_backupFolder] as String?,
      restoreCommand: restoreCommand,
    );
  }
}
