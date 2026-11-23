// ignore_for_file: library_private_types_in_public_api
import 'package:hathras/Common/wordpress_url.dart';
import 'package:hathras/Common/news_format.dart';

import 'dart:convert';
import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hathras/Common/Bold_Text2.dart';
import 'package:hathras/UI/Home.dart';
import 'package:hathras/models/banner_model.dart';
import 'package:hathras/widgets/metaslider_banner.dart';
import 'package:hathras/widgets/news_speech_button.dart';
import 'package:marquee/marquee.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';

import '../../widgets/admob/native_ads.dart';
import 'AProvider.dart';
import 'Api.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'Breaking_News.dart';

Future<List<Post>> fetchPosts() async {
  final response = await http.get(
    Uri.parse('https://hamarahathras.com/wp-json/wp/v2/posts?tags=79'),
  );

  if (response.statusCode == 200) {
    List<dynamic> data = json.decode(response.body);
    return data.map((postData) => Post.fromJson(postData)).toList();
  } else {
    throw Exception('Failed to load posts');
  }
}

class Post {
  final String title;
  final String imageUrl;

  Post({required this.title, required this.imageUrl});

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      title: stripWordPressHtml(json['title']?['rendered']), // Title
      imageUrl: json['featured_media'] != null
          ? 'https://hamarahathras.com/wp-json/wp/v2/media/${json['featured_media']}'
          : '', // Image URL (assuming 'featured_media' is the media ID)
    );
  }
}

class MyHome extends StatefulWidget {
  const MyHome({super.key});

  @override
  _MyHomeState createState() => _MyHomeState();
}

class _MyHomeState extends State<MyHome> {
  final ScrollController _feedScrollController = ScrollController();
  int _feedReloadKey = 0;
  final PostServices postser = PostServices();
  final List<String> banners = [];
  final List<Map<String, dynamic>> bannersList = [];
  final List<String> slider = [];

  Future<void> _fetchBanner() async {
    final response = await http.get(
      Uri.parse(
        'https://hamarahathras.com/wp-content/uploads/custom-api/fetch_header_slider1.php',
      ),
    );

    if (response.statusCode == 200) {
      final dynamic data = json.decode(response.body);
      final BannerModel bannerList = BannerModel.fromJson(data['data']);

      final List<String> imageList = [];

      String htmlString = bannerList.postContent ??
          '''<figure><img src="https://hamarahathras.com/wp-content/uploads/elementor/thumbs/02a4e493-9e1e-4726-a185-8cf80051bb7f-qk9siiucj00vssfxh2hcrl3x8q1n83o2q3h7wrul8c.jpeg" alt="02a4e493-9e1e-4726-a185-8cf80051bb7f" /></figure><figure><img src="https://hamarahathras.com/wp-content/uploads/elementor/thumbs/556a4b53-250f-4720-9a31-4caafdcc035b-1-qkpj33xh89euyd9hqlsj9kudhlvcg2p7ntmjslmmt8.jpeg" alt="556a4b53-250f-4720-9a31-4caafdcc035b" /></figure>''';
      RegExp imageTagRegExp = RegExp(r'<img\s+src="([^"]+)"');
      // Find all matches
      Iterable<RegExpMatch> matches = imageTagRegExp.allMatches(htmlString);

      // Extract and print all image URLs
      List<String> imageUrls = matches.map((match) => match.group(1)!).toList();
      List<String> uniqueImageUrls = imageUrls.toSet().toList();
      // log("url======>${uniqueImageUrls.length}");
      log("url3======>${jsonEncode(uniqueImageUrls)}");

      for (int j = 0; j < uniqueImageUrls.length; j++) {
        String url = uniqueImageUrls[j];
        // log("index======>$j");
        log("url3======>$url");
        if (!imageList.contains(url)) {
          imageList.add(url);
        }
      }
      log("imageList======>${imageList.length.toString()}");
      log("imageList======>${imageList.toString()}");

      setState(() {
        banners.addAll(imageList);
      });

      //  data.map((json) => Post.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load posts');
    }
  }

  Future<void> _fetchSliderBanner() async {
    final response = await http.get(
      Uri.parse(
        'https://hamarahathras.com/wp-content/uploads/custom-api/fetch_slider2.php',
      ),
    );

    if (response.statusCode == 200) {
      final dynamic data = json.decode(response.body);
      BannerModel bannerList = BannerModel.fromJson(data);

      final List<String> imageList = [];

      // log("bannerList===>${bannerList.length.toString()}");
      // log("bannerList===>${data.toString()}");
      String htmlString = bannerList.postContent ??
          '''<figure><img src="https://hamarahathras.com/wp-content/uploads/elementor/thumbs/02a4e493-9e1e-4726-a185-8cf80051bb7f-qk9siiucj00vssfxh2hcrl3x8q1n83o2q3h7wrul8c.jpeg" alt="02a4e493-9e1e-4726-a185-8cf80051bb7f" /></figure><figure><img src="https://hamarahathras.com/wp-content/uploads/elementor/thumbs/556a4b53-250f-4720-9a31-4caafdcc035b-1-qkpj33xh89euyd9hqlsj9kudhlvcg2p7ntmjslmmt8.jpeg" alt="556a4b53-250f-4720-9a31-4caafdcc035b" /></figure>''';
      RegExp imageTagRegExp = RegExp(r'<img\s+src="([^"]+)"');

      // Find all matches
      Iterable<RegExpMatch> matches = imageTagRegExp.allMatches(htmlString);

      // Extract and print all image URLs
      List<String> imageUrls = matches.map((match) => match.group(1)!).toList();
      List<String> uniqueImageUrls = imageUrls.toSet().toList();

      for (int j = 0; j < uniqueImageUrls.length; j++) {
        String url = uniqueImageUrls[j];
        log("url======>$url");
        if (!imageList.contains(url)) {
          imageList.add(url);
        }
      }
      // log("imageList======>${imageList.length.toString()}");
      log("imageList======>${imageList.toString()}");

      List<String> newBannerList = [];
      for (var element in imageList) {
        for (var element2 in imageList) {
          RegExp regExp = RegExp(r'<img[^>]+src="([^"]+)"[^>]*alt="([^"]*)"');
          var match2 = regExp.firstMatch(element2);
          var match = regExp.firstMatch(element);
          if (match != null && match2 != null) {
            String src2 = match2.group(1)!;
            String alt2 = match2.group(2)!;
            String alt = match.group(2)!;
            if (alt != alt2) {
              banners.add(src2);
            }
            // if (src != alt) {}
          }
        }

        newBannerList.add(element);
      }

      setState(() {
        slider.addAll(imageList);
        // if (imageList.length > 2) {
        //   slider.sublist(2, imageList.length);
        // }
      });

      //  data.map((json) => Post.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load posts');
    }
  }

  Future<void> fetchScrollingText() async {
    try {
      final response = await http.get(
        Uri.parse("https://hamarahathras.com/wp-json/wp/v2/posts?_embed"),
      );
      if (response.statusCode == 200) {
        var res = jsonDecode(response.body);
        List list = (res as List);
        log("scrollingText=====>$res");

        List<String> postTitleArry = list
            .map((e) => stripWordPressHtml(e['title']?['rendered']))
            .toList();
        log("scrollingText=====>$scrollingText");
        setState(() {
          scrollingText = postTitleArry.join(' | ');
        });
        // scrollingText=postTitleArry.
      } else {
        throw Exception('Failed to load posts');
      }
    } catch (e) {
      log('Unable to load the latest news ticker: $e');
    }
  }

  // Function to fetch banners from the API and stream the result
  Stream<List<Map<String, dynamic>>> bannerStream({int? bannerType}) async* {
    const String apiUrl = 'https://hamarahathras.com/wp-json/custom/v1/slides';

    try {
      // Perform the API request
      final response = await http.get(Uri.parse(apiUrl));

      // Check if the request was successful
      if (response.statusCode == 200) {
        // The endpoint wraps slides in { success, count, data }.
        final dynamic decoded = json.decode(response.body);
        final dynamic rawBanners = decoded is List
            ? decoded
            : (decoded is Map ? decoded['data'] : null);
        if (rawBanners is! List) {
          throw const FormatException('Unexpected banner API response format');
        }

        // Keep only usable image entries and tolerate numeric or string banner_type values.
        final List<Map<String, dynamic>> bannerUrls = rawBanners
            .whereType<Map>()
            .map((banner) => Map<String, dynamic>.from(banner))
            .where(
              (banner) =>
                  banner['image'] is String &&
                  (banner['image'] as String).trim().isNotEmpty,
            )
            .toList();
        final List<Map<String, dynamic>> filteredBanners = bannerType == null
            ? bannerUrls
            : bannerUrls
                .where(
                  (banner) =>
                      banner['banner_type']?.toString() ==
                      bannerType.toString(),
                )
                .toList();
        yield filteredBanners;
      } else {
        throw Exception('Failed to load banners');
      }
    } catch (error) {
      // Handle errors and yield an empty list or an error message
      print('Error fetching banners: $error');
      yield [];
    }
  }

  String scrollingText =
      'This is your scrolling news content. It will move from right to left continuously.';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchScrollingText();
    });
  }

  @override
  void dispose() {
    _feedScrollController.dispose();
    super.dispose();
  }

  // Function to build the image slider widget
  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _feedReloadKey++);
        },
        child: SingleChildScrollView(
          controller: _feedScrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: bannerStream(bannerType: 0),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const AspectRatio(
                      aspectRatio: 2.4,
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.red),
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (snapshot.hasData) {
                    return CarouselSlider(
                      items: (snapshot.data ?? [])
                          .map(
                            (value) =>
                                _buildImageSliderNetwork(h, value['image']),
                          )
                          .toList(),
                      options: CarouselOptions(
                        autoPlay: true,
                        aspectRatio: 2.4,
                        enlargeCenterPage: true,
                        viewportFraction: 1,
                      ),
                    );
                  } else {
                    return const Center(child: Text('No banners available.'));
                  }
                },
              ),

              // Breaking News Ticker
              Material(
                elevation: 10,
                color: Colors.red,
                child: Container(
                  height: 35,
                  decoration: const BoxDecoration(color: Colors.black),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              height: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              color: Colors.red,
                              child: const Center(
                                child: Text(
                                  'Latest News',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.0,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                color: Colors.blue.shade900,
                                child: Marquee(
                                  text: scrollingText,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.0,
                                  ),
                                  scrollAxis: Axis.horizontal,
                                  blankSpace: 20.0,
                                  velocity: 50.0,
                                  startPadding: 10.0,
                                  accelerationDuration: const Duration(
                                    seconds: 1,
                                  ),
                                  accelerationCurve: Curves.linear,
                                  decelerationDuration: const Duration(
                                    seconds: 1,
                                  ),
                                  decelerationCurve: Curves.easeOut,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              StreamBuilder<List<Map<String, dynamic>>>(
                stream: bannerStream(bannerType: 1),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const AspectRatio(
                      aspectRatio: 2.4,
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.red),
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (snapshot.hasData) {
                    return CarouselSlider(
                      items: (snapshot.data ?? [])
                          .map(
                            (value) =>
                                _buildImageSliderNetwork(h, value['image']),
                          )
                          .toList(),
                      options: CarouselOptions(
                        autoPlay: true,
                        aspectRatio: 2.4,
                        enlargeCenterPage: true,
                        viewportFraction: 1,
                      ),
                    );
                  } else {
                    return const Center(child: Text('No banners available.'));
                  }
                },
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    'bnews'.tr,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              CarouselWidget(),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    'nNews'.tr,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              // Text(scrollingText),/
              PaginatedPostsList(
                key: ValueKey(_feedReloadKey),
                scrollController: _feedScrollController,
                maxPosts: null,
                bannerBuilder: (context) => Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: StreamBuilder<List<Map<String, dynamic>>>(
                    stream: bannerStream(bannerType: 0),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const AspectRatio(
                          aspectRatio: 2.4,
                          child: Center(
                            child: CircularProgressIndicator(color: Colors.red),
                          ),
                        );
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }
                      return CarouselSlider(
                        items: (snapshot.data ?? [])
                            .map(
                              (value) =>
                                  _buildImageSliderNetwork(h, value['image']),
                            )
                            .toList(),
                        options: CarouselOptions(
                          autoPlay: true,
                          aspectRatio: 2.4,
                          enlargeCenterPage: true,
                          viewportFraction: 1,
                        ),
                      );
                    },
                  ),
                ),
                itemBuilder: (context, post, index) {
                  final title = stripWordPressHtml(post['title']?['rendered']);
                  final renderedContent =
                      post['content']?['rendered']?.toString() ?? '';
                  final content = stripWordPressHtml(renderedContent);
                  final contentImages =
                      extractWordPressImageUrls(renderedContent);
                  final imageUrl = post['_embedded']?['wp:featuredmedia']?[0]
                          ?['source_url'] ??
                      '';
                  final formattedTime = formatWordPressDate(
                    post['date'],
                    dateGmt: post['date_gmt'],
                  );

                  // Assuming categories are embedded under 'wp:term'
                  final category = post['_embedded']?['wp:term']?[0]?[0]
                          ?['name'] ??
                      'Uncategorized';
                  final author = post['_embedded']?['author']?[0]?['name'] ??
                      'Unknown Author';
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PostDetailPage(
                            title: title,
                            content: content,
                            imageUrl: imageUrl,
                            link: (post['link'] ?? 'https://hamarahathras.com/')
                                .toString(),
                            contentImages: contentImages,
                            author: author, // Pass author name
                            time: formattedTime, // Pass formatted time
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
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
                                          maxLines: 2, // Limit title to 2 lines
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
                                      width: 125, // Set the width of the image
                                      height:
                                          100, // Set the height of the image
                                      fit: BoxFit
                                          .cover, // Ensure the image covers the entire space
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
      ),
    );
  }

  Widget buildCarouselItem(double h, double w, String title) {
    return Container(
      height: h * 0.22,
      width: w * 0.75,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.asset(
                'Assets/Images/logo.jpg',
                errorBuilder: (context, error, stackTrace) {
                  return const Center(child: Icon(Icons.error, size: 50));
                },
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.black, fontSize: 16.0),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Method to build the image slider
  Widget _buildImageSlider(double height, String imagePath) {
    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: Container(
        width: double.infinity,
        height: height * 0.12,
        decoration: BoxDecoration(
          color: Colors.blueGrey,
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
        child: ClipRRect(child: Image.asset(imagePath, fit: BoxFit.fill)),
      ),
    );
  }

  // Method to build the image slider
  Widget _buildImageSliderNetwork(double height, String imagePath) {
    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          // borderRadius: BorderRadius.circular(10),
        ),
        child: ClipRRect(
          // borderRadius: BorderRadius.circular(10), // Added border radius for consistency
          child: Image.network(
            secureWordPressImageUrl(imagePath),
            fit: BoxFit.fill,
            loadingBuilder: (
              BuildContext context,
              Widget child,
              ImageChunkEvent? loadingProgress,
            ) {
              if (loadingProgress == null) return child;
              return Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          (loadingProgress.expectedTotalBytes ?? 1)
                      : null,
                ),
              );
            },
            errorBuilder:
                (BuildContext context, Object error, StackTrace? stackTrace) {
              return const Center(
                child: Icon(Icons.error, color: Colors.red),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _fetchGoogleSheetBanner() async {
    final response = await http.get(
      Uri.parse(
        'https://sheets.googleapis.com/v4/spreadsheets/YOUR_SHEET_ID/values/YOUR_RANGE?key=YOUR_API_KEY',
      ),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> rows = data['values'];

      for (var row in rows) {
        // Assuming the first column is the image URL
        if (row.isNotEmpty) {
          String imageUrl = row[0];
          if (!banners.contains(imageUrl)) {
            banners.add(imageUrl);
          }
        }
      }

      setState(() {
        // Update the UI if necessary
      });
    } else {
      throw Exception('Failed to load data from Google Sheets');
    }
  }
}

class PostDetailPage extends StatefulWidget {
  final String title;
  final String content;
  final String imageUrl;
  final String author;
  final String time;
  final List<String> contentImages;
  final String link;

  // Updated constructor with optional parameters
  const PostDetailPage({
    super.key,
    required this.title,
    required this.content,
    required this.imageUrl,
    this.author = 'Unknown Author', // Default value for author
    this.time = 'Not Available', // Default value for time
    this.contentImages = const [],
    this.link = 'https://hamarahathras.com/',
  });
  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  String get _shareText => '${widget.title}\n${widget.link}';

  Future<void> _shareNormally() async {
    await Share.share(_shareText);
  }

  Future<void> _shareToWhatsApp() async {
    await launchUrl(
      Uri.parse('https://wa.me/?text=${Uri.encodeComponent(_shareText)}'),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _shareToFacebook() async {
    await launchUrl(
      Uri.parse(
        'https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent(widget.link)}',
      ),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _shareToX() async {
    await launchUrl(
      Uri.parse(
        'https://x.com/intent/post?text=${Uri.encodeComponent(widget.title)}&url=${Uri.encodeComponent(widget.link)}',
      ),
      mode: LaunchMode.externalApplication,
    );
  }

  final ScrollController _detailScrollController = ScrollController();

  @override
  void dispose() {
    _detailScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: const CustomAppBar(isBackBtn: true),
      body: SingleChildScrollView(
        controller: _detailScrollController,
        padding: const EdgeInsets.only(bottom: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                children: [
                  const SizedBox(height: 10),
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
                  const SizedBox(height: 18),
                ],
              ),
            ),
            MetaSliderBanner(height: h * 0.18),
            if (widget.imageUrl.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: h * 0.42),
                  child: SizedBox(
                    width: double.infinity,
                    child: Image.network(
                      secureWordPressImageUrl(widget.imageUrl),
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.image_not_supported_outlined),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: 'Share on WhatsApp',
                    onPressed: _shareToWhatsApp,
                    icon: Image.asset('Assets/Images/mywhats.png',
                        width: 28, height: 28),
                  ),
                  IconButton(
                    tooltip: 'Share on Facebook',
                    onPressed: _shareToFacebook,
                    icon: Image.asset('Assets/Images/myface.png',
                        width: 28, height: 28),
                  ),
                  IconButton(
                    tooltip: 'Share on X',
                    onPressed: _shareToX,
                    icon: Image.asset('Assets/Images/x-logo.png',
                        width: 28, height: 28),
                  ),
                  IconButton(
                    tooltip: 'More sharing options',
                    onPressed: _shareNormally,
                    icon: const Icon(Icons.share),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                children: [
                  const SizedBox(height: 20),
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
                  const SizedBox(height: 12),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: BoldText2(name: 'Author by', fontsize: 18),
                  ),
                  Container(
                    height: h * 0.14,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(width: 2, color: Colors.black),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.grey,
                            child: Icon(
                              Icons.person,
                              color: Colors.blueGrey,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 20),
                          BoldText2(
                            name: widget.author,
                            fontsize: 20,
                            color: Colors.black,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        'nNews'.tr,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  PaginatedPostsList(
                    scrollController: _detailScrollController,
                    itemBuilder: (context, post, index) {
                      final title =
                          stripWordPressHtml(post['title']?['rendered']);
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

                      // Extract author name
                      final author = post['_embedded']?['author']?[0]
                              ?['name'] ??
                          'Unknown Author';

                      // Extract category (optional)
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
                                link: (post['link'] ??
                                        'https://hamarahathras.com/')
                                    .toString(),
                                contentImages: contentImages,
                                author: author, // Pass author name
                                time: formattedTime, // Pass formatted time
                              ),
                            ),
                          );
                        },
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
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            category,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: Colors.red,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 18,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Row(
                                            children: [
                                              // Text(
                                              //   'By $author',
                                              //   style: TextStyle(
                                              //     fontSize: 14,
                                              //     fontWeight: FontWeight.bold,
                                              //     color: Colors.grey[700],
                                              //   ),
                                              // ),
                                              const SizedBox(width: 10),
                                              Text(
                                                formattedTime,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (imageUrl.isNotEmpty)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          8.0,
                                        ),
                                        child: Image.network(
                                          secureWordPressImageUrl(imageUrl),
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return const Icon(
                                              Icons.error,
                                              size: 50,
                                            );
                                          },
                                          width: 125,
                                          height: 100,
                                          fit: BoxFit.fill,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                              ],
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
      // Main provides the persistent footer banner for this tab.
    );
  }

  // Widget _buildImageSlider(double height, String imagePath) {
  //   return Padding(
  //     padding: const EdgeInsets.all(2.0),
  //     child: Container(
  //       width: double.infinity,
  //       height: height * 0.12,
  //       decoration: BoxDecoration(
  //         color: Colors.blueGrey,
  //         borderRadius: BorderRadius.circular(10),
  //         boxShadow: [
  //           BoxShadow(
  //             color: Colors.grey.withOpacity(0.5),
  //             spreadRadius: 5,
  //             blurRadius: 7,
  //             offset: const Offset(0, 3),
  //           ),
  //         ],
  //       ),
  //       child: ClipRRect(
  //         child: Image.asset(
  //           imagePath,
  //           fit: BoxFit.fill,
  //         ),
  //       ),
  //     ),
  //   );
  // }
}

// Method to build the image slider
Widget _buildImageSliderNetwork(double height, String imagePath) {
  return Padding(
    padding: const EdgeInsets.all(0),
    child: Container(
      width: double.infinity,
      // height: height * 0.12,
      decoration: BoxDecoration(
        color: Colors.white,
        // color: Colors.blueGrey.withOpacity(0.),
        // color: Colors.blueGrey,
        // borderRadius: BorderRadius.circular(10),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.grey.withOpacity(0.5),
        //     spreadRadius: 5,
        //     blurRadius: 7,
        //     offset: const Offset(0, 3),
        //   ),
        // ],
      ),
      child: ClipRRect(
        // borderRadius: BorderRadius.circular(10), // Added border radius for consistency
        child: Image.asset(
          imagePath.isNotEmpty
              ? imagePath
              : 'Assets/Images/default_image.png', // Use a default asset image
          fit: BoxFit.fill,
          // scale: 10,
          // Removed loadingBuilder as it is not defined for Image.asset
          errorBuilder:
              (BuildContext context, Object error, StackTrace? stackTrace) {
            return const Center(
              child: Text('No Image', style: TextStyle(color: Colors.grey)),
            );
          },
        ),
      ),

      //     Image.network(
      //   imagePath,
      //   fit: BoxFit.fill,
      //   loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
      //     if (loadingProgress == null) return child;
      //     return Center(
      //       child: CircularProgressIndicator(
      //         value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / (loadingProgress.expectedTotalBytes ?? 1) : null,
      //       ),
      //     );
      //   },
      //   errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
      //     return const Center(child: const Icon(Icons.error, color: Colors.red));
      //   },
      // )
      //  Image.network(
      //   imagePath,
      //   fit: BoxFit.fill,
      // ),
      // ),
    ),
  );
}
