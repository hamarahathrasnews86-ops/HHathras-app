import 'dart:convert';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hathras/Common/news_format.dart';
import 'package:hathras/Common/wordpress_url.dart';
import 'package:hathras/UI/Details_News.dart';
import 'package:http/http.dart' as http;
import 'package:shimmer/shimmer.dart';

class Post {
  const Post({
    required this.id,
    required this.title,
    required this.content,
    required this.contentImages,
    required this.publicationTime,
    required this.link,
    this.imageUrl = '',
  });

  final int id;
  final String title;
  final String content;
  final List<String> contentImages;
  final String imageUrl;
  final String publicationTime;
  final String link;

  factory Post.fromJson(Map<String, dynamic> json) {
    final titleData = json['title'];
    final contentData = json['content'];
    final renderedContent =
        contentData is Map ? (contentData['rendered'] ?? '').toString() : '';
    final embedded = json['_embedded'];
    final mediaList = embedded is Map ? embedded['wp:featuredmedia'] : null;
    final media =
        mediaList is List && mediaList.isNotEmpty ? mediaList.first : null;
    final image = media is Map ? (media['source_url'] ?? '').toString() : '';

    return Post(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: stripWordPressHtml(
        titleData is Map ? titleData['rendered'] : titleData,
      ),
      content: stripWordPressHtml(renderedContent),
      contentImages: extractWordPressImageUrls(renderedContent),
      imageUrl: image,
      publicationTime: formatWordPressDate(
        json['date'],
        dateGmt: json['date_gmt'],
      ),
      link: (json['link'] ?? '').toString(),
    );
  }
}

class CarouselWidget extends StatefulWidget {
  const CarouselWidget({super.key});

  @override
  State<CarouselWidget> createState() => _CarouselWidgetState();
}

class _CarouselWidgetState extends State<CarouselWidget> {
  late Future<List<Post>> _posts;

  @override
  void initState() {
    super.initState();
    _posts = fetchPosts();
  }

  Future<List<Post>> fetchPosts() async {
    final uri = Uri.parse('https://hamarahathras.com/wp-json/wp/v2/posts')
        .replace(queryParameters: {
      'tags': '79',
      '_embed': '1',
      'per_page': '30',
      'orderby': 'date',
      'order': 'desc',
    });
    final response = await http.get(uri).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) {
      throw Exception('Breaking news returned HTTP ${response.statusCode}.');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('WordPress returned invalid breaking news.');
    }
    return decoded
        .whereType<Map>()
        .map((item) => Post.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  Widget _imagePlaceholder(BuildContext context, {double? height}) => Container(
        height: height,
        width: double.infinity,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Icon(
          Icons.image_not_supported_outlined,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          size: 34,
        ),
      );

  Widget _breakingImage(String url, BuildContext context, {double? height}) {
    if (url.isEmpty) return _imagePlaceholder(context, height: height);
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Image.network(
          secureWordPressImageUrl(url),
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) =>
              _imagePlaceholder(context, height: height),
        ),
      ),
    );
  }

  Widget _buildCarouselItem(Post post) {
    return InkWell(
      onTap: () => Get.to(
        () => Details_News(
          hleo: post.link,
          title: post.title,
          time: post.publicationTime,
          content: post.content,
          contentImages: post.contentImages,
          imageUrl: post.imageUrl,
        ),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Expanded(
              flex: 7,
              child: _breakingImage(post.imageUrl, context),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      post.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      post.publicationTime,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadingCard(double height, double width) => SizedBox(
        height: height,
        width: width,
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Card(
            child: Column(children: [
              Expanded(child: Container(color: Colors.white)),
              const SizedBox(height: 42),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Post>>(
      future: _posts,
      builder: (context, snapshot) {
        final width = MediaQuery.sizeOf(context).width;
        if (snapshot.connectionState == ConnectionState.waiting) {
          return CarouselSlider(
            options: CarouselOptions(height: 250, viewportFraction: 0.8),
            items: List.generate(3, (_) => _loadingCard(234, width * 0.75)),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Breaking news could not be loaded.'),
          );
        }
        final posts = snapshot.data ?? const <Post>[];
        if (posts.isEmpty) return const SizedBox.shrink();
        return CarouselSlider(
          items: posts.map(_buildCarouselItem).toList(growable: false),
          options: CarouselOptions(
            height: 250,
            viewportFraction: 0.8,
            scrollDirection: Axis.horizontal,
          ),
        );
      },
    );
  }
}
