import 'package:hathras/Common/wordpress_url.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hathras/widgets/admob/native_ads.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';

import '../Details_News.dart';
// Assuming you have the Details_News page

class Post {
  final int id;
  final String title;
  final String content;
  final String? imageUrl;
  final String author;
  final String publicationTime;
  final String link; // Add this field for the news URL

  Post({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    required this.author,
    required this.publicationTime,
    required this.link,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      title: json['title']['rendered'],
      content: json['content']['rendered'],
      imageUrl: json['_links']['wp:featuredmedia'] != null ? json['_links']['wp:featuredmedia'][0]['href'] : null,
      author: json['_embedded']?['author']?[0]?['name'] ?? 'Unknown Author',
      publicationTime: json['date'] ?? 'Unknown Time',
      link: json['link'], // Fetch the link from the API
    );
  }
}

Future<String?> _fetchImageUrl(String url) async {
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonData = json.decode(response.body);
    return jsonData['media_details']['sizes']['full']['source_url'];
  } else {
    return null;
  }
}

Future<List<Post>> _fetchPosts() async {
  final response = await http.get(Uri.parse('https://hamarahathras.com/wp-json/wp/v2/posts?categories=47'));

  if (response.statusCode == 200) {
    final List<dynamic> data = json.decode(response.body);
    List<Post> posts = [];

    for (var postJson in data) {
      Post post = Post.fromJson(postJson);
      if (post.imageUrl != null) {
        post = Post(
          link: post.link,
          publicationTime: post.publicationTime,
          author: post.author,
          id: post.id,
          title: post.title,
          content: post.content,
          imageUrl: await _fetchImageUrl(post.imageUrl!),
        );
      }
      posts.add(post);
    }

    return posts;
  } else {
    throw Exception('Failed to load posts');
  }
}

class SadhaBad extends StatefulWidget {
  const SadhaBad({super.key});

  @override
  State<SadhaBad> createState() => _SadhaBadState();
}

class _SadhaBadState extends State<SadhaBad> {
  String hleo = 'https://hamarahathras.com/category/%e0%a4%b8%e0%a4%be%e0%a4%a6%e0%a4%be%e0%a4%ac%e0%a4%be%e0%a4%a6/';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Post>>(
        future: _fetchPosts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.red));
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No posts found"));
          } else {
            return ListView.builder(
              shrinkWrap: true, // Prevent overflow
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final post = snapshot.data![index];
                final title = post.title;
                final content = post.content.replaceAll(RegExp(r'<[^>]*>'), ''); // Remove HTML tags
                final author = post.author;
                final publicationTime = post.publicationTime;
                if (index % 3 == 0 && index != 0) {
                  return NativeAdWidget(
                    constraints: const BoxConstraints(),
                    height: MediaQuery.of(context).size.height * 0.22,
                    width: MediaQuery.of(context).size.width * 0.75,
                  );
                }
                return InkWell(
                  onTap: () {
                    Get.to(() => Details_News(
                          hleo: post.link, // Pass the specific news URL
                          time: publicationTime,
                          author: author,
                          title: title,
                          content: content,
                          imageUrl: post.imageUrl ?? '', // Provide empty string if imageUrl is null
                        ));
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Column(
                                      children: [
                                        Text(
                                          title,
                                          maxLines: 2,
                                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                        ),
                                        Row(
                                          children: [
                                            Text(
                                              publicationTime,
                                              style: TextStyle(fontSize: 16),
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Container(
                                    height: 100,
                                    width: 125,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20), // Add border radius
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10), // Clip the child to match the border radius
                                      child: Image.network(
                                        secureWordPressImageUrl(post.imageUrl!),
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Icon(Icons.error, size: 50);
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          if (post.imageUrl == null || post.imageUrl!.isEmpty) Text(content),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
