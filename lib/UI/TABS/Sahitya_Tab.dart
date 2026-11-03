import 'package:hathras/Common/wordpress_url.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hathras/widgets/admob/native_ads.dart';
import 'package:http/http.dart' as http;

class Post {
  final int id;
  final String title;
  final String content;
  final String? imageUrl;
  final String author;
  final String publicationTime;

  Post({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    required this.author,
    required this.publicationTime,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      title: json['title']['rendered'],
      content: json['content']['rendered'],
      imageUrl: json['_links']['wp:featuredmedia'] != null ? json['_links']['wp:featuredmedia'][0]['href'] : null,
      author: json['_embedded']?['author']?[0]?['name'] ?? 'Unknown Author',
      publicationTime: json['date'] ?? 'Unknown Time',
    );
  }
}

Future<List<Post>> _fetchPosts() async {
  final response = await http.get(Uri.parse('https://hamarahathras.com/wp-json/wp/v2/posts?categories=64'));

  if (response.statusCode == 200) {
    final List<dynamic> data = json.decode(response.body);
    return data.map((json) => Post.fromJson(json)).toList();
  } else {
    throw Exception('Failed to load posts');
  }
}

class Sahitya extends StatefulWidget {
  const Sahitya({super.key});

  @override
  State<Sahitya> createState() => _SahityaState();
}

class _SahityaState extends State<Sahitya> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Post>>(
        future: _fetchPosts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: const CircularProgressIndicator(color: Colors.red));
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("No posts found"));
          } else {
            return ListView.builder(
              shrinkWrap: true, // Add this to prevent overflow
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final post = snapshot.data![index];
                final title = post.title;
                final content = post.content.replaceAll(RegExp(r'<[^>]*>'), ''); // Remove HTML tags
                final imageUrl = ''; // Extract image URL if available
                final author = post.author ?? "Unknown Author";
                final publicationTime = post.publicationTime ?? "Unknown Time";
                if (index % 3 == 0 && index != 0) {
                  return NativeAdWidget(
                    constraints: const BoxConstraints(),
                    height: MediaQuery.of(context).size.height * 0.22,
                    width: MediaQuery.of(context).size.width * 0.75,
                  );
                }
                return Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 10),
                      if (imageUrl.isNotEmpty)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Text(content),
                            ),
                            SizedBox(
                              height: 180,
                              width: 120,
                              child: Image.network(
                                secureWordPressImageUrl(imageUrl),
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(Icons.error, size: 50);
                                },
                              ),
                            ),
                          ],
                        ),
                      if (imageUrl.isEmpty) Text(content),
                    ],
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
