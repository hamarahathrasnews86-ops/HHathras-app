import 'dart:convert';

import 'package:hathras/Common/wordpress_url.dart';
import 'package:hathras/Common/news_format.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hathras/Common/Colors.dart';
import 'package:hathras/UI/Home.dart';
import 'package:hathras/UI/Main.dart';
import 'package:hathras/widgets/admob/banner_ads.dart';
import 'package:hathras/widgets/admob/native_ads.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:hathras/widgets/metaslider_banner.dart';
import 'package:hathras/widgets/news_speech_button.dart';

import 'TABS/FirstTab.dart';
import 'TABS/Api.dart' show PaginatedPostsList;

import 'package:carousel_slider/carousel_controller.dart';

class PostService {
  final String baseUrl = "https://hamarahathras.com/wp-json/wp/v2/posts?_embed";

  Future<List> fetchPosts() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load posts');
      }
    } catch (e) {
      throw Exception('Error fetching data: $e');
    }
  }
}

class Details_News extends StatefulWidget {
  final String title;
  final String content;
  final String imageUrl;
  final Color scaffoldColor;
  final String time;
  final String hleo;
  final String author;
  final String link;
  final List<String> contentImages;
  Details_News({
    this.hleo = 'https://hamarahathras.com/',
    required this.title,
    this.link = 'https://hamarahathras.com/',
    this.author = 'unknown author',
    this.contentImages = const [],
    this.time = 'Not Available',
    required this.content,
    required this.imageUrl,
    this.scaffoldColor = Colors.white,
    // Optional
  });

  @override
  State<Details_News> createState() => _Details_NewsState();
}

class _Details_NewsState extends State<Details_News> {
  final ScrollController _relatedNewsController = ScrollController();
  // FlutterTts _flutterTts = FlutterTts();
  // // Initialize TTS and configure settings
  // void initTTS() {
  //   _flutterTts.setLanguage("en-US");
  //   _flutterTts.setSpeechRate(0.5); // Slow down speech rate
  //   _flutterTts.setVolume(1.0); // Set volume to maximum
  //   _flutterTts.setPitch(1.0); // Set pitch
  // }
  //
  // // Function to speak the content
  // void speakContent() async {
  //   await _flutterTts.speak(widget.content);
  // }

  @override
  void initState() {
    super.initState();
    // initTTS(); // Initialize the TTS engine
  }

  @override
  void dispose() {
    _relatedNewsController.dispose();
    super.dispose();
  }

  String get _shareText => '${widget.title}\n${widget.hleo}';

  Future<void> _shareToWhatsApp() async {
    await launchUrl(
      Uri.parse('https://wa.me/?text=${Uri.encodeComponent(_shareText)}'),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _shareToFacebook() async {
    await launchUrl(
      Uri.parse(
        'https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent(widget.hleo)}',
      ),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _shareToX() async {
    await launchUrl(
      Uri.parse(
        'https://x.com/intent/post?text=${Uri.encodeComponent(widget.title)}&url=${Uri.encodeComponent(widget.hleo)}',
      ),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _shareNormally() async {
    await Share.share(_shareText);
  }

  Color _getAppBarColor(String? colorName) {
    if (colorName == null || colorName.isEmpty) {
      return Colors.black; // Default to black if no color is provided
    }
    try {
      // Check if the color name is a valid material color
      return Color(int.parse(colorName, radix: 16)).withOpacity(1.0);
    } catch (e) {
      // Fallback to black if parsing fails
      return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: const CustomAppBar(isBackBtn: true),
      body: SingleChildScrollView(
        controller: _relatedNewsController,
        padding: const EdgeInsets.only(bottom: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'न्यूज डेस्क, हमारा हाथरस:\nTime: ${widget.time}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      NewsSpeechButton(
                          title: widget.title, content: widget.content),
                    ],
                  ),
                ],
              ),
            ),
            MetaSliderBanner(height: h * 0.18),
            if (widget.imageUrl.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: h * 0.42),
                  child: SizedBox(
                    width: double.infinity,
                    child: ColoredBox(
                      color:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: Image.network(
                        secureWordPressImageUrl(widget.imageUrl),
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Center(
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.topRight,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment
                          .end, // Align the buttons to the right
                      children: [
                        IconButton(
                          tooltip: 'Share on WhatsApp',
                          onPressed: _shareToWhatsApp,
                          icon: Image.asset(
                            'Assets/Images/mywhats.png',
                            width: 32,
                            height: 32,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Share on Facebook',
                          onPressed: _shareToFacebook,
                          icon: Image.asset(
                            'Assets/Images/myface.png',
                            width: 32,
                            height: 32,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Share on X',
                          onPressed: _shareToX,
                          icon: Image.asset(
                            'Assets/Images/x-logo.png',
                            width: 28,
                            height: 28,
                          ),
                        ),
                        IconButton(
                          tooltip: 'More sharing options',
                          onPressed: _shareNormally,
                          icon: const Icon(Icons.share),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  Text(widget.content, style: const TextStyle(fontSize: 16)),
                  for (final image in widget.contentImages)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: h * 0.55),
                        child: SizedBox(
                          width: double.infinity,
                          child: Image.network(
                            secureWordPressImageUrl(image),
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                  const Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      "Recent News",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  PaginatedPostsList(
                    scrollController: _relatedNewsController,
                    itemBuilder: (context, post, index) {
                      final title = stripWordPressHtml(
                        post['title']?['rendered'],
                      );
                      final renderedContent =
                          post['content']?['rendered']?.toString() ?? '';
                      final content = stripWordPressHtml(renderedContent);
                      final contentImages =
                          extractWordPressImageUrls(renderedContent);
                      final imageUrl = post['_embedded']?['wp:featuredmedia']
                              ?[0]?['source_url'] ??
                          '';
                      final formattedTime = formatWordPressDate(
                        post['date'],
                        dateGmt: post['date_gmt'],
                      );

                      // Assuming categories are embedded under 'wp:term'
                      final category = post['_embedded']?['wp:term']?[0]?[0]
                              ?['name'] ??
                          'Uncategorized';
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PostDetailPage(
                                title: title,
                                content: content,
                                imageUrl: imageUrl,
                                contentImages: contentImages,
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(
                                8.0,
                              ), // Add padding inside the card
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        // Make the text area take available space
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment
                                              .start, // Align text to the start
                                          children: [
                                            Text(
                                              category, // Display the post category
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: Colors
                                                    .red, // Highlight the category
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              title,
                                              maxLines:
                                                  2, // Limit title to 2 lines
                                              overflow: TextOverflow
                                                  .ellipsis, // Add ellipsis if the text overflows
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(
                                              height: 5,
                                            ), // Add spacing
                                            Text(
                                              formattedTime, // Display the formatted date and time
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors
                                                    .grey, // Use a lighter color for time
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          8.0,
                                        ), // Rounded corners for the image
                                        child: Image.network(
                                          secureWordPressImageUrl(imageUrl),
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return const Icon(
                                              Icons.error,
                                              size: 50,
                                            );
                                          },
                                          width:
                                              125, // Set the width of the image
                                          height:
                                              100, // Set the height of the image
                                          fit: BoxFit
                                              .fill, // Ensure the image covers the entire space
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ), // Add space between the image and content
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BannerAdWidget(),
    );
  }
}
