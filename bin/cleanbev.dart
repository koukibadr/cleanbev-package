import 'package:cleanbev/cleanbev.dart';
import 'package:cleanbev/common/constants.dart';
import 'package:cleanbev/src/asset_restore_handler.dart';

Future<void> main(List<String> arguments) async {
  final CleanbevArgResults config = CleanbevArgTransform().parse(arguments);
  if (config.showHelp) {
    print(CleanbevArgTransform().usage);
    return;
  } else if (config.showVersion) {
    print('cleanbev: $version');
    return;
  }

  if (config.restoreCommand != null) {
    
    AssetRestoreHandler restoreHandler = AssetRestoreHandler(
      config.restoreCommand!,
    );
    restoreHandler.restoreAssets();

  } else {
    final AssetsListParser parser = AssetsListParser(
      config: config,
    );
    parser.parse();
  }
}
