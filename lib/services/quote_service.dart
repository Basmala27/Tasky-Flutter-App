import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

class QuoteService {
  static const String _apiUrl = 'https://api.quotable.io/quotes/random';
  static const String _fallbackQuote = '"Focus on being productive, not busy." - Tim Ferriss';

  http.Client _getHttpClient() {
    if (kDebugMode) {
      return http.Client();
    }
    return http.Client();
  }

  Future<http.Response> _makeRequest(String url, {Map<String, String>? headers}) async {
    final client = _getHttpClient();
    try {
      final httpClient = HttpClient()
        ..badCertificateCallback = (X509Certificate cert, String host, int port) {
          debugPrint('Certificate warning for $host - allowing in debug mode');
          return kDebugMode;
        };

      final request = await httpClient.getUrl(Uri.parse(url));
      if (headers != null) {
        headers.forEach((key, value) {
          request.headers.add(key, value);
        });
      }

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();

      return http.Response(responseBody, response.statusCode);
    } finally {
      client.close();
    }
  }

  Future<String> fetchRandomQuote() async {
    try {
      final response = await _makeRequest(
        _apiUrl,
        headers: {'Accept': 'application/json'},
      ).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          debugPrint('Quote API timeout');
          throw Exception('Timeout');
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (data.isNotEmpty) {
          final quoteData = data[0] as Map<String, dynamic>;
          final content = quoteData['content'] as String? ?? '';
          final author = quoteData['author'] as String? ?? 'Unknown';

          if (content.isNotEmpty) {
            debugPrint('Quote fetched successfully: $content');
            return '"$content" - $author';
          }
        }
      } else if (response.statusCode == 429) {
        debugPrint('Quote API rate limit exceeded');
      } else {
        debugPrint('Quote API returned status: ${response.statusCode}');
      }

      return _fallbackQuote;
    } catch (e) {
      debugPrint('Error fetching quote: $e');
      return _fallbackQuote;
    }
  }

  Future<List<String>> fetchMultipleQuotes({int limit = 3}) async {
    try {
      final response = await _makeRequest(
        '$_apiUrl?limit=$limit',
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((quoteData) {
          final content = quoteData['content'] as String? ?? '';
          final author = quoteData['author'] as String? ?? 'Unknown';
          return '"$content" - $author';
        }).toList();
      }

      return [_fallbackQuote];
    } catch (e) {
      debugPrint('Error fetching quotes: $e');
      return [_fallbackQuote];
    }
  }
}
