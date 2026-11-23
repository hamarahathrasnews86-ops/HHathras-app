import 'package:hathras/Common/wordpress_url.dart';
import 'package:hathras/Common/news_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'Details_News.dart';
import 'TABS/FirstTab.dart';

class Post {
  final String title;
  final String? imageUrl;
  final String content;

  Post({required this.title, this.imageUrl, required this.content});

  factory Post.fromJson(Map<String, dynamic> json) {
    final title = stripWordPressHtml(json['title']?['rendered']);
    final imageUrl =
        json['_embedded']?['wp:featuredmedia']?[0]?['source_url'] ?? null;
    final content = json['content']['rendered'] ?? '';

    return Post(title: title, imageUrl: imageUrl, content: content);
  }
}

class Search extends StatefulWidget {
  const Search({super.key});

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  final PostService postService = PostService();
  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Image.asset(
              'Assets/Images/app.png',
              height: h * 0.0,
              fit: BoxFit.cover,
            ),
            Spacer(), // This pushes everything to the left
          ],
        ),
        titleSpacing: 0.0,
        leading: Container(),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  prefixIcon: Icon(Icons.search, color: Colors.black),
                  hintText: "Search News",
                ),
                // Restrict input to only numbers, underscores, and alphabetic characters
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]')),
                ],
              ),
              SizedBox(height: 20),
              FutureBuilder<List>(
                future: postService.fetchPosts(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(color: Colors.red),
                    );
                  } else if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(child: Text("No posts found"));
                  } else {
                    return ListView.builder(
                      shrinkWrap: true, // Prevent overflow
                      physics:
                          NeverScrollableScrollPhysics(), // Prevent scrolling inside the list
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) {
                        final post = snapshot.data![index];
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
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: Colors
                                                    .red, // Highlight the category
                                              ),
                                            ),
                                            SizedBox(height: 5),
                                            Text(
                                              title,
                                              maxLines:
                                                  2, // Limit title to 2 lines
                                              overflow: TextOverflow
                                                  .ellipsis, // Add ellipsis if the text overflows
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight
                                                    .bold, // Bold title for emphasis
                                              ),
                                            ),
                                            SizedBox(height: 5), // Add spacing
                                            Text(
                                              formattedTime, // Display the formatted date and time
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors
                                                    .grey, // Use a lighter color for time
                                              ),
                                            ),
                                            // Add spacing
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
                                            return Icon(
                                              Icons.error,
                                              size: 50,
                                            );
                                          },
                                          width:
                                              100, // Set the width of the image
                                          height:
                                              100, // Set the height of the image
                                          fit: BoxFit
                                              .fill, // Ensure the image covers the entire space
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ), // Add space between the image and content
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
            ],
          ),
        ),
      ),
    );
  }
}
