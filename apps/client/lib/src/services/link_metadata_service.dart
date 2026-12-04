import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;

class LinkPreviewMetadata {
  const LinkPreviewMetadata({
    this.title,
    this.description,
    this.imageUrl,
    this.faviconUrl,
  });

  final String? title;
  final String? description;
  final String? imageUrl;
  final String? faviconUrl;
}

/// Reads common HTML preview fields when the host permits a client-side fetch.
/// Network, timeout, malformed HTML, and browser CORS failures are optional.
class LinkMetadataService {
  const LinkMetadataService();

  Future<LinkPreviewMetadata?> fetch(Uri uri) async {
    try {
      final response = await http
          .get(uri, headers: const {'Accept': 'text/html'})
          .timeout(const Duration(seconds: 5));
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          !(response.headers['content-type'] ?? '').contains('text/html')) {
        return null;
      }
      final document = html_parser.parse(response.body);
      String? meta(String selector, String attribute) =>
          document.querySelector(selector)?.attributes[attribute]?.trim();
      String? resolve(String? value) {
        if (value == null || value.isEmpty) return null;
        return uri.resolve(value).toString();
      }

      final title = _firstNonEmpty([
        meta('meta[property="og:title"]', 'content'),
        meta('meta[name="twitter:title"]', 'content'),
        document.querySelector('title')?.text,
      ]);
      final description = _firstNonEmpty([
        meta('meta[property="og:description"]', 'content'),
        meta('meta[name="description"]', 'content'),
        meta('meta[name="twitter:description"]', 'content'),
      ]);
      final icon = document
          .querySelector('link[rel~="icon"], link[rel="apple-touch-icon"]')
          ?.attributes['href'];
      final result = LinkPreviewMetadata(
        title: title,
        description: description,
        imageUrl: resolve(
          _firstNonEmpty([
            meta('meta[property="og:image"]', 'content'),
            meta('meta[name="twitter:image"]', 'content'),
          ]),
        ),
        faviconUrl: resolve(icon),
      );
      if (result.title == null &&
          result.description == null &&
          result.imageUrl == null &&
          result.faviconUrl == null) {
        return null;
      }
      return result;
    } catch (_) {
      return null;
    }
  }

  String? _firstNonEmpty(Iterable<String?> values) {
    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }
}
