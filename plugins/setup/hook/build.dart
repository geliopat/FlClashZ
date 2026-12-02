import 'dart:io';

import 'package:hooks/hooks.dart';
import 'package:setup_hooks/setup_hooks.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    if (input.userDefines['build_assets'] == false) {
      stdout.writeln('Skipping the Go core build: user-define build_assets=false');
      return;
    }
    await const CoreBuilder().run(input: input, output: output);
  });
}
