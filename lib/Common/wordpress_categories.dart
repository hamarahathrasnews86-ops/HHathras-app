import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

@immutable
class WordPressCategory {
  const WordPressCategory({
    required this.id,
    required this.name,
    required this.slug,
    required this.link,
    required this.imageUrl,
  });

  final int id;
  final String name;
  final String slug;
  final String link;
  final String imageUrl;

  factory WordPressCategory.fromJson(Map<String, dynamic> json) {
    return WordPressCategory(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      link: (json['link'] ?? '').toString(),
      imageUrl: (json['z_taxonomy_image_url'] ?? '').toString(),
    );
  }
}

class WordPressCategoryService {
  WordPressCategoryService._();

  static const List<String> _requestedOrder = [
    'हाथरस शहर',
    'सादाबाद',
    'सिकन्दराराऊ',
    'सासनी',
    'आसपास',
    'देश विदेश',
    'खेल',
    'नौकरियां',
    'सरकारी योजनाएं',
    'प्रमुख रक्त दाता',
    'उठावनी/शोक सूचना',
    'आज के दर्शन',
    'येलो पेजेस',
    'बस समय',
    'रेल समय',
    'खरीद/बिक्री',
    'साहित्य',
    'हाथरस-का-इतिहास',
    'Uncategorized',
  ];

  static const Map<String, Set<int>> _knownIds = {
    'हाथरस शहर': {46},
    'सादाबाद': {47},
    'सिकन्दराराऊ': {51},
    'सासनी': {53},
    'आसपास': {50},
    'देश विदेश': {49},
    'खेल': {29},
    'नौकरियां': {45},
    'प्रमुख रक्त दाता': {65},
    'उठावनी/शोक सूचना': {133},
    'आज के दर्शन': {48},
    'येलो पेजेस': {58},
    'बस समय': {55},
    'रेल समय': {57},
    'साहित्य': {64},
    'हाथरस-का-इतिहास': {66},
    'Uncategorized': {1},
  };

  static Future<List<WordPressCategory>>? _cachedRequest;

  static Future<List<WordPressCategory>> fetchCategories({
    bool refresh = false,
  }) {
    if (refresh || _cachedRequest == null) {
      _cachedRequest = _fetchCategories();
    }
    return _cachedRequest!;
  }

  static Future<List<WordPressCategory>> _fetchCategories() async {
    const endpoint = 'https://hamarahathras.com/wp-json/wp/v2/categories';
    final categories = <WordPressCategory>[];
    const pageSize = 100;

    for (var page = 1; page <= 20; page++) {
      final uri = Uri.parse(endpoint).replace(queryParameters: {
        'page': '$page',
        'per_page': '$pageSize',
        'hide_empty': 'false',
        'orderby': 'id',
        'order': 'asc',
      });
      final response = await http.get(uri).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw Exception(
            'WordPress categories returned HTTP ${response.statusCode}.');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const FormatException(
            'WordPress returned an invalid category list.');
      }
      categories.addAll(
        decoded.whereType<Map>().map(
              (item) => WordPressCategory.fromJson(
                Map<String, dynamic>.from(item),
              ),
            ),
      );

      final totalPages = int.tryParse(
            response.headers['x-wp-totalpages'] ?? '',
          ) ??
          (decoded.length < pageSize ? page : page + 1);
      if (page >= totalPages || decoded.length < pageSize) break;
    }

    final visible = <WordPressCategory>[];
    final usedIds = <int>{};
    for (final requestedName in _requestedOrder) {
      final wanted = _normalize(requestedName);
      final knownIds = _knownIds[requestedName] ?? const <int>{};
      final matches = categories.where((category) {
        if (usedIds.contains(category.id) || _isExcludedCategory(category)) {
          return false;
        }
        if (knownIds.contains(category.id)) return true;
        return _normalize(category.name) == wanted ||
            _normalize(category.slug) == wanted;
      });
      final match = matches.isEmpty ? null : matches.first;
      if (match != null) {
        visible.add(match);
        usedIds.add(match.id);
      }
    }
    if (visible.isEmpty) {
      throw const FormatException('WordPress did not return any categories.');
    }
    return visible;
  }

  static String _normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');

  static bool _isExcludedCategory(WordPressCategory category) {
    final text = '${category.slug} ${category.name}'.toLowerCase();
    final isBookFilmTicket = (text.contains('ticket') &&
            (text.contains('book') || text.contains('film'))) ||
        (text.contains('बुक') &&
            (text.contains('फिल्म') || text.contains('टिकट')));
    final isLiveNews = (text.contains('live') && text.contains('news')) ||
        (text.contains('लाइव') &&
            (text.contains('न्यूज') ||
                text.contains('न्यूज़') ||
                text.contains('समाचार')));

    return text.contains('trend') ||
        text.contains('ट्रेंडिंग') ||
        isBookFilmTicket ||
        text.contains('entertainment') ||
        text.contains('मनोरंजन') ||
        text.contains('weather') ||
        text.contains('मौसम') ||
        isLiveNews ||
        text.contains('education') ||
        text.contains('शिक्षा');
  }
}
