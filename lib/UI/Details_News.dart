import 'package:hathras/Common/wordpress_url.dart';
import 'dart:convert';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hathras/Common/Colors.dart';
import 'package:hathras/UI/Home.dart';
import 'package:hathras/UI/Main.dart';
import 'package:hathras/config/config.dart';
import 'package:hathras/widgets/admob/banner_ads.dart';
import 'package:hathras/widgets/admob/native_ads.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;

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
  Details_News({
    this.hleo = 'https://hamarahathras.com/',
    required this.title,
    this.link = 'https://hamarahathras.com/',
    this.author = 'unknown author',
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

  void shareContent() async {
    final String titleToShare = widget.title; // Title to share
    final String imageUrl = widget.imageUrl; // Image URL you want to share
    final String partialLink = widget.hleo; // Partial valid category link

    // Message to share
    final String shareMessage = '$titleToShare\n $partialLink';

    // WhatsApp sharing URL scheme
    final String whatsAppUrl =
        'https://wa.me/?text=${Uri.encodeComponent(shareMessage)}';

    try {
      // Launch WhatsApp with the pre-filled message
      final launched = await launch(whatsAppUrl);
      if (!launched) {
        // If WhatsApp fails, share the text link using Share plugin
        Share.share(shareMessage);
      }
    } catch (e) {
      // On any error, fallback to general sharing
      Share.share(shareMessage);
    }
  }

  void shareAcrossSocialMedia() async {
    final String titleToShare = widget.title;
    final String imageUrl = widget.imageUrl;
    final String partialLink = widget.hleo;

    // Message to share
    final String shareMessage = '$titleToShare\n$partialLink';

    try {
      // If none of the above methods work, fallback to the general sharing using Share plugin
      Share.share(shareMessage);
    } catch (e) {
      // If anything fails, fallback to general sharing
      Share.share(shareMessage);
    }
  }

  void _launchFacebookURL() async {
    final Uri url = Uri.parse('https://www.facebook.com/hathrashamaranews');
    if (!await launchUrl(url)) {
      print('Could not launch $url');
    }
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
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        'न्यूज डेस्क, हमारा हाथरस:\nTime: ${widget.time}', // Adding "Time: " before the time
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            CarouselSlider(
              items: [
                ...banners3List.map((value) {
                  return _buildImageSliderNetwork(h, value);
                }),
              ],
              options: CarouselOptions(
                // height: h * 0.1x/8,
                autoPlay: true,
                enlargeCenterPage: true,
                viewportFraction: 1.0,
              ),
            ),
            if (widget.imageUrl.isNotEmpty)
              Stack(
                children: [
                  Image.network(
                    secureWordPressImageUrl(widget.imageUrl),
                    errorBuilder: (context, error, stackTrace) {
                      return Image.asset(
                        'Assets/Images/logo.jpg',
                        fit: BoxFit.fill,
                      );
                    },
                    fit: BoxFit.fill,
                  ),
                ],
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
                          onPressed: shareContent, // Share on WhatsApp
                          icon: Image.asset(
                            'Assets/Images/mywhats.png',
                            width: 32,
                            height: 32,
                          ),
                        ),
                        IconButton(
                          onPressed: _launchFacebookURL,
                          icon: Image.asset(
                            'Assets/Images/myface.png',
                            width: 32,
                            height: 32,
                          ),
                        ),
                        IconButton(
                          onPressed: shareAcrossSocialMedia,
                          icon: Image.asset(
                            'Assets/Images/mylg.png',
                            width: 32,
                            height: 32,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  Text(
                    widget.content,
                    style: const TextStyle(fontSize: 16),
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
                    bannerBuilder: (context) => Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CarouselSlider(
                        items: [
                          _buildImageSlider(h, "Assets/Images/car1.jpg"),
                          _buildImageSlider(h, "Assets/Images/car2.jpg"),
                          _buildImageSlider(h, "Assets/Images/car3.jpg"),
                          _buildImageSlider(h, "Assets/Images/car4.jpg"),
                          _buildImageSlider(h, "Assets/Images/car5.jpg"),
                        ],
                        options: CarouselOptions(
                          height: h * 0.18,
                          autoPlay: true,
                          enlargeCenterPage: true,
                          viewportFraction: 1.0,
                        ),
                      ),
                    ),
                    itemBuilder: (context, post, index) {
                      final title = post['title']['rendered'];
                      final content = post['content']['rendered'].replaceAll(
                          RegExp(r'<[^>]*>'), ''); // Remove HTML tags
                      final imageUrl = post['_embedded']?['wp:featuredmedia']
                              ?[0]?['source_url'] ??
                          '';
                      final date = post['date']; // Get the post date
                      final formattedDate = DateTime.tryParse(date ?? '') ??
                          DateTime.now(); // Handle malformed dates safely
                      final formattedTime =
                          "${formattedDate.day}-${formattedDate.month}-${formattedDate.year} ${formattedDate.hour}:${formattedDate.minute}"; // Format date and time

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
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 8),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(
                                  8.0), // Add padding inside the card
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
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            const SizedBox(
                                                height: 5), // Add spacing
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
                                            8.0), // Rounded corners for the image
                                        child: Image.network(
                                          secureWordPressImageUrl(imageUrl),
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return const Icon(Icons.error,
                                                size: 50);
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
                                      height:
                                          10), // Add space between the image and content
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
            )
          ],
        ),
      ),
      bottomNavigationBar: const BannerAdWidget(),
    );
  }

  Widget _buildImageSlider(double height, String imagePath) {
    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          height: 30,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.5),
                spreadRadius: 5,
                blurRadius: 7,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
                10), // Ensure the image respects the rounded corners
            child: Image.asset(
              imagePath,
              fit: BoxFit.fill,
            ),
          ),
        ),
      ),
    );
  }

  // Method to build the image slider
  Widget _buildImageSliderNetwork(double height, String imagePath) {
    return Image.asset(
      imagePath.isNotEmpty
          ? imagePath
          : 'Assets/Images/default_image.png', // Use a default asset image
      fit: BoxFit.fill,
      errorBuilder:
          (BuildContext context, Object error, StackTrace? stackTrace) {
        return const Center(
          child: Text(
            'No Image',
            style: TextStyle(color: Colors.grey),
          ),
        );
      },
    );
  }
}
