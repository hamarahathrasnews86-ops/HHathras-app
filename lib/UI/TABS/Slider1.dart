import 'package:hathras/Common/wordpress_url.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:carousel_slider/carousel_slider.dart'; // Import carousel_slider

class FeaturedImagePage extends StatefulWidget {
  @override
  _FeaturedImagePageState createState() => _FeaturedImagePageState();
}

class _FeaturedImagePageState extends State<FeaturedImagePage> {
  List<String> imageUrls = []; // List to store image URLs

  @override
  void initState() {
    super.initState();
    fetchFeaturedImages();
  }

  Future<void> fetchFeaturedImages() async {
    // URL for the specific post ID
    final response = await http.get(Uri.parse('https://hamarahathras.com/wp-json/wp/v2/posts/422180'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        // Check if the post has a featured image and get the media ID
        if (data.containsKey('featured_media') && data['featured_media'] != null) {
          var featuredMediaId = data['featured_media'];
          fetchFeaturedImageUrl(featuredMediaId); // Fetch the image URL using the media ID
        }

        // Extract image URLs from content (if available in the post content)
        var content = data['content']['rendered'];
        final RegExp imageRegExp = RegExp(r'<img.*?src="(.*?)".*?>');
        final matches = imageRegExp.allMatches(content);

        for (var match in matches) {
          imageUrls.add(match.group(1) ?? '');
        }
      });
    } else {
      print('Failed to fetch data: ${response.statusCode}');
    }
  }

  // Fetch the image URL using the media ID from the featured image
  Future<void> fetchFeaturedImageUrl(int mediaId) async {
    final response = await http.get(Uri.parse('https://hamarahathras.com/wp-json/wp/v2/media/$mediaId'));

    if (response.statusCode == 200) {
      final mediaData = jsonDecode(response.body);
      setState(() {
        // Check if the media contains a source URL
        if (mediaData.containsKey('source_url')) {
          var imageUrl = mediaData['source_url'];
          imageUrls.add(imageUrl); // Add the featured image URL to the list
        }
      });
    } else {
      print('Failed to fetch media: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Featured Images'),
      ),
      body: Center(
        child: imageUrls.isNotEmpty
            ? SingleChildScrollView(
                // Wrapping the Column in SingleChildScrollView for scrolling
                child: Column(
                  children: [
                    CarouselSlider.builder(
                      itemCount: imageUrls.length,
                      itemBuilder: (BuildContext context, int index, int realIndex) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Wrap the Image widget in an Expanded widget to avoid overflow
                            Expanded(
                              child: Image.network(
                                secureWordPressImageUrl(imageUrls[index]),
                                fit: BoxFit.cover,
                                width: MediaQuery.of(context).size.width, // Full screen width
                              ),
                            ),
                            SizedBox(height: 20),
                          ],
                        );
                      },
                      options: CarouselOptions(
                        autoPlay: true,
                        enlargeCenterPage: true,
                        aspectRatio: 2.0,
                        enlargeFactor: 0.3,
                        scrollPhysics: BouncingScrollPhysics(),
                        viewportFraction: 1.0,
                      ),
                    ),
                  ],
                ),
              )
            : CircularProgressIndicator(color: Colors.red),
      ),
    );
  }
}
