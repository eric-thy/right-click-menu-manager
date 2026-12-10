import 'dart:convert';
import 'dart:io';

import 'constants.dart';

class UpdateInfo {
  const UpdateInfo({
    required this.tag,
    required this.name,
    required this.notes,
    required this.url,
    required this.publishedAt,
    required this.prerelease,
  });

  final String tag;
  final String name;
  final String notes;
  final String url;
  final String publishedAt;
  final bool prerelease;
}

class UpdateService {
  UpdateService._();

  static final UpdateService instance = UpdateService._();

  Future<UpdateInfo?> fetchLatest({required String channel}) async {
    final uri = Uri.parse(channel == 'preview' ? allReleasesApi : latestReleaseApi);
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 12)
      ..idleTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'RightClickMenuManager/$appVersion (Windows)',
      );
      request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
      final response = await request.close().timeout(const Duration(seconds: 15));
      if (response.statusCode == HttpStatus.notFound) return null;
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('GitHub API HTTP ${response.statusCode}');
      }
      final body = await response.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      dynamic selected;
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map &&
              item['draft'] != true &&
              (channel != 'preview' || item['prerelease'] == true)) {
            selected = item;
            break;
          }
        }
      } else if (decoded is Map && decoded['draft'] != true) {
        selected = decoded;
      }
      if (selected is! Map) return null;
      return UpdateInfo(
        tag: (selected['tag_name'] ?? '').toString(),
        name: (selected['name'] ?? selected['tag_name'] ?? '').toString(),
        notes: (selected['body'] ?? '').toString(),
        url: (selected['html_url'] ?? releasesUrl).toString(),
        publishedAt: (selected['published_at'] ?? '').toString(),
        prerelease: selected['prerelease'] == true,
      );
    } finally {
      client.close(force: true);
    }
  }

  bool isNewer(String latest, String current) {
    final a = _parts(latest);
    final b = _parts(current);
    for (var i = 0; i < 3; i++) {
      if (a[i] != b[i]) return a[i] > b[i];
    }
    return false;
  }

  List<int> _parts(String value) {
    final matches = RegExp(r'\d+').allMatches(value).map((m) => int.tryParse(m.group(0)!) ?? 0).toList();
    return [for (var i = 0; i < 3; i++) i < matches.length ? matches[i] : 0];
  }
}
