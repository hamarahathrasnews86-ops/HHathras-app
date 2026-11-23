import 'dart:convert';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:hathras/Common/wordpress_url.dart';
import 'package:http/http.dart' as http;

/// Displays the images configured in MetaSlider 512074 on the WordPress site.
class MetaSliderBanner extends StatefulWidget {
  const MetaSliderBanner({super.key, required this.height});

  final double height;

  @override
  State<MetaSliderBanner> createState() => _MetaSliderBannerState();
}

class _MetaSliderBannerState extends State<MetaSliderBanner> {
  static const int _sliderId = 512074;
  late Future<List<String>> _images = _loadImages();

  Future<List<String>> _loadImages() async {
    try {
      // MetaSlider exposes each slide as an `ml-slide` post. Its slug/title
      // include the parent slider ID, and `_embed` supplies the image URL.
      final uri = Uri.parse(
        'https://hamarahathras.com/wp-json/wp/v2/ml-slide',
      ).replace(queryParameters: {
        '_embed': '1',
        // The endpoint's supported sort fields do not include `menu_order`.
        // The current slides for 512074 are recent, so fetch a small newest
        // page and filter it by the slider ID in each slide's slug/title.
        'per_page': '20',
        'orderby': 'date',
        'order': 'desc',
      });
      final response = await http.get(uri).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw StateError('MetaSlider request failed (${response.statusCode}).');
      }

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! List) return const [];

      final images = decoded
          .whereType<Map>()
          .where((slide) {
            final slug = (slide['slug'] ?? '').toString();
            final title = slide['title'];
            final renderedTitle = title is Map
                ? (title['rendered'] ?? '').toString()
                : title.toString();
            return slug.startsWith('slider-$_sliderId') ||
                renderedTitle.contains('Slider $_sliderId');
          })
          .map((slide) {
            final embedded = slide['_embedded'];
            final media = embedded is Map ? embedded['wp:featuredmedia'] : null;
            final firstMedia =
                media is List && media.isNotEmpty ? media.first : null;
            final source = firstMedia is Map ? firstMedia['source_url'] : null;
            return (source ?? '').toString().trim();
          })
          .where(
              (url) => url.startsWith('https://') || url.startsWith('http://'))
          .toSet()
          .toList(growable: false);
      if (images.isEmpty) {
        throw StateError(
            'WordPress returned no images for MetaSlider $_sliderId.');
      }
      return images;
    } catch (_) {
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: _images,
      builder: (context, snapshot) {
        final images = snapshot.data ?? const <String>[];
        if (images.isEmpty) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return SizedBox(
              height: widget.height,
              child: const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          if (snapshot.hasError) {
            return SizedBox(
              height: widget.height,
              child: Center(
                child: TextButton.icon(
                  onPressed: () => setState(() {
                    _images = _loadImages();
                  }),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reload banners'),
                ),
              ),
            );
          }
          return SizedBox(
            height: widget.height,
            child: Center(
              child: TextButton.icon(
                onPressed: () => setState(() {
                  _images = _loadImages();
                }),
                icon: const Icon(Icons.refresh),
                label: const Text('Banner temporarily unavailable · Retry'),
              ),
            ),
          );
        }
        return CarouselSlider(
          items: images
              .map(
                (url) => SizedBox.expand(
                  child: Image.network(
                    secureWordPressImageUrl(url),
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              )
              .toList(growable: false),
          options: CarouselOptions(
            height: widget.height,
            autoPlay: images.length > 1,
            enlargeCenterPage: images.length > 1,
            viewportFraction: 1,
          ),
        );
      },
    );
  }
}
