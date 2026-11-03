import 'package:hathras/Common/wordpress_url.dart';
import 'dart:convert';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hathras/Common/Colors.dart';
import 'package:hathras/UI/Details_News.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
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

class DetailPageColor extends StatefulWidget {
  final String title;
  final String content;
  final String imageUrl;
  final Color scaffoldColor;
  final String hleo;
  final String author;
  final String time;

  DetailPageColor({
    this.time = '',
    this.author = 'Unknown author',
    required this.title,
    required this.content,
    required this.imageUrl,
    this.scaffoldColor = Colors.white,
    this.hleo = 'https://hamarahathras.com/',
    // Optional
  });

  @override
  State<DetailPageColor> createState() => _DetailPageColorState();
}

class _DetailPageColorState extends State<DetailPageColor> {
  final PostService postService = PostService();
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

  // Share the URL
  void shareText() {
    Share.share('https://hamarahathras.com');
  }

  void shareOnWhatsApp() async {
    final String linkToShare = widget.hleo; // Website link
    final String imageUrl = widget.imageUrl; // Image URL you want to share
    final String imageTitle = widget.title; // Title to share

    // Use asterisks (*) to make the title bold in WhatsApp
    final String whatsAppMessage = '*$imageTitle*\n$linkToShare\nImage: $imageUrl';

    // WhatsApp sharing URL scheme
    final String whatsAppUrl = 'https://wa.me/?text=${Uri.encodeComponent(whatsAppMessage)}';

    try {
      // Launch WhatsApp with the pre-filled message
      final launched = await launch(whatsAppUrl);
      if (!launched) {
        // If launching WhatsApp fails, fall back to sharing the text
        Share.share(whatsAppMessage);
      }
    } catch (e) {
      // If the WhatsApp link fails, share the text link using Share
      Share.share(whatsAppMessage);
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
      backgroundColor: widget.scaffoldColor,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Image.asset(
              'Assets/Images/app.png',
              height: h * 0.05,
              fit: BoxFit.cover,
            ),
            Spacer(), // This pushes everything to the left
          ],
        ),
        titleSpacing: -40.0,
        leading: Container(),
      ),
      body: SingleChildScrollView(
        // Make the entire body scrollable
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Padding(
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    'न्यूज डेस्क, हमारा हाथरस:\nTime: ${widget.time}', // Adding "Time: " before the time
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
              SizedBox(
                height: 10,
              ),
              if (widget.imageUrl.isNotEmpty)
                Image.network(
                  secureWordPressImageUrl(widget.imageUrl),
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.error, size: 50);
                  },
                  width: double.infinity,
                  height: 200, // Adjust the height as needed
                  fit: BoxFit.cover,
                ),
              SizedBox(height: 10),
              Divider(),
              Text(
                widget.content,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    "Recent News",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              FutureBuilder<List>(
                future: postService.fetchPosts(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator(color: Colors.red));
                  } else if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(child: Text("No posts found"));
                  } else {
                    return ListView.builder(
                      shrinkWrap: true, // Prevent overflow
                      physics: NeverScrollableScrollPhysics(), // Prevent scrolling inside the list
                      itemCount: snapshot.data!.length + 1, // Add 1 for the "Hello World" message
                      itemBuilder: (context, index) {
                        // After displaying 3 posts, display "Hello World"
                        if (index == 3) {
                          return Padding(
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
                          );
                        }

                        // If we are before or after the "Hello World" message, display posts
                        if (index < snapshot.data!.length) {
                          final post = snapshot.data![index];
                          final title = post['title']['rendered'];
                          final content = post['content']['rendered'].replaceAll(RegExp(r'<[^>]*>'), ''); // Remove HTML tags
                          final imageUrl = post['_embedded']?['wp:featuredmedia']?[0]?['source_url'] ?? '';
                          final date = post['date']; // Get the post date
                          final formattedDate = DateTime.parse(date); // Convert date to DateTime object
                          final formattedTime = "${formattedDate.day}-${formattedDate.month}-${formattedDate.year} ${formattedDate.hour}:${formattedDate.minute}"; // Format date and time

                          // Assuming categories are embedded under 'wp:term'
                          final category = post['_embedded']?['wp:term']?[0]?[0]?['name'] ?? 'Uncategorized';

                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Details_News(
                                    title: title,
                                    content: content,
                                    imageUrl: imageUrl,
                                  ),
                                ),
                              );
                            },
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0), // Add padding inside the card
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          // Make the text area take available space
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start, // Align text to the start
                                            children: [
                                              Text(
                                                category, // Display the post category
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                  color: Colors.red, // Highlight the category
                                                ),
                                              ),
                                              SizedBox(height: 5),
                                              Text(
                                                title,
                                                maxLines: 2, // Limit title to 2 lines
                                                overflow: TextOverflow.ellipsis, // Add ellipsis if the text overflows
                                                style: TextStyle(
                                                  fontSize: 18,
                                                ),
                                              ),
                                              SizedBox(height: 5), // Add spacing
                                              Text(
                                                formattedTime, // Display the formatted date and time
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey, // Use a lighter color for time
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(8.0), // Rounded corners for the image
                                          child: Image.network(
                                            secureWordPressImageUrl(imageUrl),
                                            errorBuilder: (context, error, stackTrace) {
                                              return Icon(Icons.error, size: 50);
                                            },
                                            width: 125, // Set the width of the image
                                            height: 100, // Set the height of the image
                                            fit: BoxFit.fill, // Ensure the image covers the entire space
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 10), // Add space between the image and content
                                  ],
                                ),
                              ),
                            ),
                          );
                        }

                        return Container(); // Return empty container for any index beyond the last post
                      },
                    );
                  }
                },
              )
            ],
          ),
        ),
      ),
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
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10), // Ensure the image respects the rounded corners
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}
