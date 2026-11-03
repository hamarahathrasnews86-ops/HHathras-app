import 'package:hathras/Common/wordpress_url.dart';
import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:hathras/UI/Details_News.dart';
import 'package:hathras/widgets/admob/native_ads.dart';
import 'package:http/http.dart' as http;
import 'package:carousel_slider/carousel_slider.dart';
// import 'package:html/parser.dart' as html_parser;
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

class Post {
  final int id;
  final String title;
  final String content;
  final String? imageUrl;
  final String? time;
  final String author;
  final String publicationTime;
  final String link;

  Post({
    this.time,
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    required this.author,
    required this.publicationTime,
    required this.link,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    String cleanHtml(String htmlContent) {
      // var document = html_parser.parse(htmlContent);
      // return document.body?.text ?? '';
      return '';
    }

    return Post(
      id: json['id'],
      title: json['title']['rendered'], // Clean the title
      content: cleanHtml(json['content']['rendered']), // Clean the content
      imageUrl: json['_links']['wp:featuredmedia'] != null ? json['_links']['wp:featuredmedia'][0]['href'] : null,
      author: json['_embedded']?['author']?[0]?['name'] ?? 'Unknown Author',
      publicationTime: json['date'] ?? 'Unknown Time',
      link: json['link'] ?? '',
    );
  }
}

class CarouselWidget extends StatefulWidget {
  @override
  _CarouselWidgetState createState() => _CarouselWidgetState();
}

class _CarouselWidgetState extends State<CarouselWidget> {
  late Future<List<Post>> _posts;

  @override
  void initState() {
    super.initState();
    _posts = fetchPosts();
  }

  Future<List<Post>> fetchPosts() async {
    final response = await http.get(Uri.parse('https://hamarahathras.com/wp-json/wp/v2/posts?tags=79'));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      log("post===>${jsonEncode(data)}");
      return data.map((postData) => Post.fromJson(postData)).toList();
    } else {
      throw Exception('Failed to load posts');
    }
  }

  Widget buildCarouselItem(
    String? imageUrl,
    String title,
    String time,
    String content,
    String link,
  ) {
    return InkWell(
      onTap: () => Get.to(() => Details_News(
            hleo: link,
            title: title,
            time: time,
            content: content,
            imageUrl: imageUrl ?? 'Assets/Images/logo.jpg',
          )),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.22,
        width: MediaQuery.of(context).size.width * 0.75,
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
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FutureBuilder<String?>(
                future: getImageDetails(imageUrl), // Simulating a future for imageUrl
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(
                        height: (0.169 * MediaQuery.of(context).size.height),
                        color: Colors.white,
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return Image.asset(
                      'Assets/Images/logo.jpg',
                      fit: BoxFit.cover,
                      width: MediaQuery.of(context).size.width,
                      height: MediaQuery.of(context).size.height * 0.17,
                    );
                  } else if (snapshot.hasData) {
                    final imageUrl = snapshot.data;
                    return imageUrl != null
                        ? Image.network(
                            secureWordPressImageUrl(imageUrl),
                            errorBuilder: (context, error, stackTrace) {
                              return Image.asset(
                                'Assets/Images/logo.jpg',
                                fit: BoxFit.cover,
                                width: MediaQuery.of(context).size.width,
                                height: MediaQuery.of(context).size.height * 0.17,
                              );
                            },
                            width: MediaQuery.of(context).size.width,
                            height: MediaQuery.of(context).size.height * 0.17,
                            fit: BoxFit.fill,
                          )
                        : Image.asset(
                            'Assets/Images/logo.jpg',
                            fit: BoxFit.cover,
                            width: MediaQuery.of(context).size.width,
                            height: MediaQuery.of(context).size.height * 0.17,
                          );
                  }
                  return const SizedBox.shrink();
                },
              ),
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6.0, top: 6.0, left: 8, right: 8),
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontSize: 16.0,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Builder(builder: (context) {
                      DateTime time2 = DateTime.parse(time);
                      String formattedTime = "${time2.day}-${time2.month}-${time2.year} ${time2.hour}:${time2.minute.toString().padLeft(2, '0')}"; // Format the date and time

                      return Text(
                        formattedTime,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12.0,
                        ),
                        textAlign: TextAlign.center,
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCarouselItemShimmer(double h, double w) {
    return InkWell(
      child: Container(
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
            children: [
              Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(
                  width: double.infinity,
                  height: (0.168 * h),
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(
                        height: 16, // Adjust height as needed
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const SizedBox(height: 10),
                    Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(
                        width: 100,
                        height: 8, // Adjust height as needed
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Post>>(
      future: _posts,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return CarouselSlider(
            options: CarouselOptions(
              height: 250,
              viewportFraction: 0.8,
              scrollDirection: Axis.horizontal,
            ),
            items: List.generate(
              3,
              (index) => buildCarouselItemShimmer(
                MediaQuery.of(context).size.height,
                MediaQuery.of(context).size.width,
              ),
            ),
          );
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No posts available'));
        }
        List<Post> posts = snapshot.data!;
        log("posts===>${posts.length}");
        return CarouselSlider(
          items: posts.map((post) {
            return buildCarouselItem(
              post.imageUrl,
              post.title,
              post.publicationTime,
              post.content,
              post.link,
            );
          }).toList(),
          options: CarouselOptions(
            height: 250,
            viewportFraction: 0.8,
            scrollDirection: Axis.horizontal,
          ),
        );
      },
    );
  }

  Future<String> getImageDetails(String? imageUrl) async {
    final response = await http.get(Uri.parse(imageUrl ?? 'https://hamarahathras.com/wp-json/wp/v2/media/428996'));

    if (response.statusCode == 200) {
      dynamic data = json.decode(response.body);
      log("post===>${jsonEncode(data)}");
      if (data is Map<String, dynamic>) {
        return data['guid']['rendered'].toString();
      } else {
        return "https://hamarahathras.com/wp-content/uploads/2025/01/WhatsApp-Image-2025-01-22-at-4.55.53-PM.jpeg";
      }
    } else {
      throw Exception('Failed to load posts');
    }
  }
}
