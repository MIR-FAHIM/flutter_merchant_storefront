import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Shows the installed app's real version, e.g. "Version 2.8.74 (74)",
/// read from the build so it never goes stale.
class AppVersionText extends StatelessWidget {
  const AppVersionText({
    super.key,
    this.prefix = 'Version',
    this.style,
    this.textAlign = TextAlign.center,
  });

  final String prefix;
  final TextStyle? style;
  final TextAlign textAlign;

  static final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: _info,
      builder: (context, snapshot) {
        final info = snapshot.data;
        final label = info == null
            ? ''
            : info.buildNumber.isEmpty
                ? '$prefix ${info.version}'
                : '$prefix ${info.version} (${info.buildNumber})';
        return Text(label, textAlign: textAlign, style: style);
      },
    );
  }
}
