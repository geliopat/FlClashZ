import 'dart:io';

import 'package:hooks/hooks.dart';
import 'package:setup_hooks/setup_hooks.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    if (input.userDefines['build_assets'] == false ||
        Platform.environment['FLCLASH_SKIP_NATIVE_ASSETS'] == 'true') {
      stdout.writeln(
        'Skipping the Go core build: native assets disabled for this run',
      );
      return;
    }
    await const CoreBuilder().run(input: input, output: output);
  });
}
