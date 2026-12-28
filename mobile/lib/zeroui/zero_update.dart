import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

const String kZeroUpdateRepo = 'Andyhelpw/immich';

class ZeroUpdateInfo {
  const ZeroUpdateInfo({
    required this.available,
    required this.failed,
    required this.latestVersion,
    required this.url,
    required this.notes,
  });

  final bool available;
  final bool failed;
  final String latestVersion;
  final String url;
  final String notes;
}

int zeroCompareVersions(String a, String b) {
  String clean(String value) {
    var v = value.trim();
    if (v.startsWith('v') || v.startsWith('V')) {
      v = v.substring(1);
    }
    final plus = v.indexOf('+');
    if (plus >= 0) {
      v = v.substring(0, plus);
    }
    return v;
  }

  List<int> numbers(String value) {
    final core = value.split('-').first;
    return core.split('.').map((part) => int.tryParse(part) ?? 0).toList();
  }

  final left = clean(a);
  final right = clean(b);
  final leftParts = numbers(left);
  final rightParts = numbers(right);
  final length = leftParts.length > rightParts.length ? leftParts.length : rightParts.length;
  for (var i = 0; i < length; i++) {
    final l = i < leftParts.length ? leftParts[i] : 0;
    final r = i < rightParts.length ? rightParts[i] : 0;
    if (l != r) {
      return l.compareTo(r);
    }
  }
  final leftPre = left.contains('-');
  final rightPre = right.contains('-');
  if (leftPre && !rightPre) {
    return -1;
  }
  if (!leftPre && rightPre) {
    return 1;
  }
  return left.compareTo(right);
}

Future<ZeroUpdateInfo> zeroCheckForUpdates() async {
  try {
    final packageInfo = await PackageInfo.fromPlatform();
    final response = await http
        .get(
          Uri.parse('https://api.github.com/repos/$kZeroUpdateRepo/releases/latest'),
          headers: const {'Accept': 'application/vnd.github+json', 'User-Agent': 'Immich-ZeroUI'};
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode == 404) {
      return ZeroUpdateInfo(
        available: false,
        failed: false,
        latestVersion: packageInfo.version,
        url: 'https://github.com/$kZeroUpdateRepo/releases',
        notes: '',
      );
    }
    if (response.statusCode != 200) {
      return const ZeroUpdateInfo(available: false, failed: true, latestVersion: '', url: '', notes: '');
    }
    final json = jsonDecode(response.body);
    if (json is! Map) {
      return const ZeroUpdateInfo(available: false, failed: true, latestVersion: '', url: '', notes: '');
    }
    final tag = (json['tag_name'] ?? '').toString();
    final body = (json['body'] ?? '').toString();
    final url = (json['html_url'] ?? 'https://github.com/$kZeroUpdateRepo/releases').toString();
    final available = tag.isNotEmpty && zeroCompareVersions(tag, packageInfo.version) > 0;
    return ZeroUpdateInfo(
      available: available,
      failed: false,
      latestVersion: tag,
      url: url,
      notes: body,
    );
  } catch (_) {
    return const ZeroUpdateInfo(available: false, failed: true, latestVersion: '', url: '', notes: '');
  }
}
