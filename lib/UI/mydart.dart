import 'package:hathras/Common/wordpress_url.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:hathras/UI/Home.dart';

import 'Details_News.dart';
import 'TABS/FirstTab.dart';
import 'TABS/Api.dart' show PaginatedPostsList;

class Post {
  final String title;
  final String? imageUrl;
  final String content;

  Post({required this.title, this.imageUrl, required this.content});

  factory Post.fromJson(Map<String, dynamic> json) {
    final title = json['title']['rendered'] ?? '';
    final imageUrl =
        json['_embedded']?['wp:featuredmedia']?[0]?['source_url'] ?? null;
    final content = json['content']['rendered'] ?? '';

    return Post(
      title: title,
      imageUrl: imageUrl,
      content: content,
    );
  }
}

class Helo extends StatefulWidget {
  const Helo({super.key});

  @override
  State<Helo> createState() => _HeloState();
}

class _HeloState extends State<Helo> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _resultsScrollController = ScrollController();
  Timer? _searchDebounce;
  String _searchTerm = '';

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _resultsScrollController.dispose();
    super.dispose();
  }

  void _search(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        _searchTerm = value.trim();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
        appBar: CustomAppBar(),
        // appBar: AppBar(
        //   backgroundColor: Colors.black,
        //   title: Row(
        //     mainAxisAlignment: MainAxisAlignment.start,
        //     children: [
        //       Image.asset(
        //         'Assets/Images/app.png',
        //         height: h * 0.05,
        //         fit: BoxFit.cover,
        //       ),
        //       Spacer(), // This pushes everything to the left
        //     ],
        //   ),
        //   titleSpacing: -40.0,
        //   leading: Container(),
        // ),
        body: SingleChildScrollView(
          controller: _resultsScrollController,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                TextFormField(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    prefixIcon: Icon(Icons.search,
                        color: isDark ? Colors.white70 : Colors.black54),
                    hintText: "Search News",
                    hintStyle: TextStyle(
                        color: isDark ? Colors.white54 : Colors.black54),
                  ),
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: _search,
                ),
                SizedBox(
                  height: 20,
                ),
                PaginatedPostsList(
                  key: ValueKey(_searchTerm),
                  scrollController: _resultsScrollController,
                  search: _searchTerm.isEmpty ? null : _searchTerm,
                  itemBuilder: (context, post, index) {
                    final title = post['title']['rendered'];
                    final content = post['content']['rendered']
                        .replaceAll(RegExp(r'<[^>]*>'), ''); // Remove HTML tags
                    final imageUrl = post['_embedded']?['wp:featuredmedia']?[0]
                            ?['source_url'] ??
                        '';
                    final date = post['date']; // Get the post date
                    final formattedDate = DateTime.tryParse(date ?? '') ??
                        DateTime.now(); // Guard malformed dates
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
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: Colors
                                                .red, // Highlight the category
                                          ),
                                        ),
                                        SizedBox(
                                          height: 5,
                                        ),
                                        Text(
                                          title,
                                          maxLines: 2, // Limit title to 2 lines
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
                                        8.0), // Rounded corners for the image
                                    child: Image.network(
                                      secureWordPressImageUrl(imageUrl),
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return const Icon(Icons.error,
                                            size: 50);
                                      },
                                      width: 100, // Set the width of the image
                                      height:
                                          100, // Set the height of the image
                                      fit: BoxFit
                                          .fill, // Ensure the image covers the entire space
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                  height:
                                      10), // Add space between the image and content
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                )
              ],
            ),
          ),
        ));
  }
}
