import 'package:hathras/Common/wordpress_url.dart';
import 'package:hathras/Common/news_format.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../Details_News.dart';

class NBps {
  final String baseUrl =
      "https://hamarahathras.com/category/desh-videsh/wp-json/wp/v2/posts?_embed";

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

class NBPS extends StatefulWidget {
  @override
  State<NBPS> createState() => _NBPSState();
}

class _NBPSState extends State<NBPS> {
  final NBps nbps = NBps();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List>(
        future: nbps.fetchPosts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Colors.red));
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("No posts found"));
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final post = snapshot.data![index];
                final title = stripWordPressHtml(post['title']?['rendered']);
                final renderedContent =
                    post['content']?['rendered']?.toString() ?? '';
                final content = stripWordPressHtml(renderedContent);
                final contentImages =
                    extractWordPressImageUrls(renderedContent);
                final imageUrl = post['_embedded']?['wp:featuredmedia']?[0]
                        ?['source_url'] ??
                    '';

                return InkWell(
                  onTap: () {
                    // Navigate to Details_News when a post is clicked
                    Get.to(Details_News(
                      title: title,
                      content: content,
                      contentImages: contentImages,
                      imageUrl: imageUrl,
                    ));
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (imageUrl.isNotEmpty)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      title,
                                      style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: 180,
                                  width: 120,
                                  child: Image.network(
                                    secureWordPressImageUrl(imageUrl),
                                    errorBuilder: (context, error, stackTrace) {
                                      return Icon(Icons.error, size: 50);
                                    },
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              ],
                            ),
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
