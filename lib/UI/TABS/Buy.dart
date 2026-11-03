import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PostServices {
  final String basetUrl = "https://hamarahathras.com/wp-json/wp/v2/posts?tags=79";

  Future<List> fetchedPosts() async {
    try {
      final response = await http.get(Uri.parse(basetUrl));
      if (response.statusCode == 200) {
        print("Response body: ${response.body}"); // Debugging: print the response body
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load posts');
      }
    } catch (e) {
      print("Error fetching data: $e"); // Log the error
      throw Exception('Error fetching data: $e');
    }
  }
}

class Buy extends StatelessWidget {
  final PostServices postser = PostServices();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            child: Center(
              child: Text('No Item Found!'),
              // child: CircularProgressIndicator( color:  Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
