import 'package:flutter/foundation.dart' show kIsWeb;

class ImageHelper {
  static String proxyUrl(String url) {
    if (kIsWeb && url.isNotEmpty) {
      return 'https://images.weserv.nl/?url=${Uri.encodeComponent(url)}';
    }
    return url;
  }
}