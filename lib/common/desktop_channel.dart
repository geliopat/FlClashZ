import 'dart:io';

import 'package:path/path.dart' as p;

/// The name setup.dart gives a Windows or Linux pre-release's executable.
const preExecutableName = 'FlClashXPre';

bool isPreExecutable(String executable) {
  final context = executable.contains(r'\') ? p.windows : p.posix;
  final name = context.basenameWithoutExtension(executable);
  return name == preExecutableName || name == 'FlClashZPre';
}

final bool isPreDesktopApp = isPreExecutable(Platform.resolvedExecutable);

/// Windows has one machine-wide Helper; a pre-release replaces the stable
/// service instead of registering a second listener on another port.
const appHelperServiceName = 'FlClashZHelperService';

String helperPortKeyFor(String service) =>
    'SYSTEM\\CurrentControlSet\\Services\\$service\\Runtime';
