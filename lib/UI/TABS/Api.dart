import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Post {
  String baseUrl = "https://hamarahathras.com/wp-json/wp/v2/posts?_embed";
  Future<List> getAllPost() async {
    try {
      var response = await http.get(Uri.parse(baseUrl));
      print(response);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return Future.error("Server Error");
      }
    } catch (SocketException) {
      return Future.error("Error Fetching Data");
    }
  }
}

class PostService {
  final String baseUrl = "https://hamarahathras.com/wp-json/wp/v2/posts?_embed";

  Future<List> fetchPosts(
      {int page = 1, int perPage = 10, String? search}) async {
    try {
      final queryParameters = <String, String>{
        ...Uri.parse(baseUrl).queryParameters,
        'page': page.toString(),
        'per_page': perPage.toString(),
      };
      if (search != null && search.trim().isNotEmpty) {
        queryParameters['search'] = search.trim();
      }
      final uri = Uri.parse(baseUrl).replace(queryParameters: queryParameters);
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        var res = jsonDecode(response.body);
        // print("res======>$res");

        // List<String> postTitleArry = res.map((e) => (e['title']['content'] as String));
        // postTitleArry.join('|');
        // scrollingText=postTitleArry.
        return res;
      } else {
        if (response.statusCode == 400) {
          try {
            final error = jsonDecode(response.body);
            if (error is Map &&
                error['code'] == 'rest_post_invalid_page_number') {
              return <dynamic>[];
            }
          } catch (_) {
            // Keep the normal server error below when the body is not JSON.
          }
        }
        throw Exception('Failed to load posts');
      }
    } catch (e) {
      throw Exception('Error fetching data: $e');
    }
  }
}

/// Loads news in pages as the enclosing page scrolls. A null [maxPosts] keeps
/// paging until the API has no more results.
class PaginatedPostsList extends StatefulWidget {
  const PaginatedPostsList({
    super.key,
    required this.scrollController,
    required this.itemBuilder,
    this.search,
    this.bannerBuilder,
    this.maxPosts = 40,
    this.pageSize = 10,
  });

  final ScrollController scrollController;
  final Widget Function(BuildContext context, dynamic post, int index)
      itemBuilder;
  final Widget Function(BuildContext context)? bannerBuilder;
  final String? search;
  final int? maxPosts;
  final int pageSize;

  @override
  State<PaginatedPostsList> createState() => _PaginatedPostsListState();
}

class _PaginatedPostsListState extends State<PaginatedPostsList> {
  final PostService _postService = PostService();
  final List<dynamic> _posts = [];
  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;
  Object? _error;
  int _requestToken = 0;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_checkScrollPosition);
    _loadNextPage();
  }

  @override
  void didUpdateWidget(covariant PaginatedPostsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_checkScrollPosition);
      widget.scrollController.addListener(_checkScrollPosition);
    }
    if (oldWidget.search != widget.search) {
      _requestToken++;
      _posts.clear();
      _page = 1;
      _hasMore = true;
      _loading = false;
      _error = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadNextPage());
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_checkScrollPosition);
    super.dispose();
  }

  void _checkScrollPosition() {
    if (!widget.scrollController.hasClients || _loading || !_hasMore) return;
    final position = widget.scrollController.position;
    if (position.extentAfter < 500) _loadNextPage();
  }

  Future<void> _loadNextPage() async {
    if (_loading ||
        !_hasMore ||
        (widget.maxPosts != null && _posts.length >= widget.maxPosts!)) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });

    final requested = widget.maxPosts == null
        ? widget.pageSize
        : (widget.maxPosts! - _posts.length).clamp(1, widget.pageSize).toInt();
    final requestToken = _requestToken;
    try {
      final result = await _postService.fetchPosts(
        page: _page,
        perPage: requested,
        search: widget.search,
      );
      if (!mounted || requestToken != _requestToken) return;
      setState(() {
        _posts.addAll(result.take(requested));
        _page++;
        _hasMore = result.length >= requested &&
            (widget.maxPosts == null || _posts.length < widget.maxPosts!);
        _loading = false;
      });
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _checkScrollPosition());
    } catch (error) {
      if (!mounted || requestToken != _requestToken) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _posts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator(color: Colors.red)),
      );
    }
    if (_error != null && _posts.isEmpty) {
      return Center(
        child: TextButton.icon(
          onPressed: _loadNextPage,
          icon: const Icon(Icons.refresh),
          label: const Text('Could not load news. Tap to retry.'),
        ),
      );
    }
    if (_posts.isEmpty) return const Center(child: Text('No posts found'));

    final showBanner = widget.bannerBuilder != null && _posts.length > 3;
    final showFooter = _loading || _error != null;
    final footerIndex = _posts.length + (showBanner ? 1 : 0);
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _posts.length + (showBanner ? 1 : 0) + (showFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (showBanner && index == 3) return widget.bannerBuilder!(context);
        if (showFooter && index == footerIndex) {
          if (_loading) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child:
                  Center(child: CircularProgressIndicator(color: Colors.red)),
            );
          }
          return Center(
            child: TextButton.icon(
              onPressed: _loadNextPage,
              icon: const Icon(Icons.refresh),
              label: const Text('Could not load more news. Tap to retry.'),
            ),
          );
        }
        final postIndex = showBanner && index > 3 ? index - 1 : index;
        return widget.itemBuilder(context, _posts[postIndex], postIndex);
      },
    );
  }
}

class PostServices {
  final String basetUrl =
      "https://hamarahathras.com/wp-json/wp/v2/posts?tags=79";

  Future<List> fetchedPosts() async {
    try {
      final response = await http.get(Uri.parse(basetUrl));
      if (response.statusCode == 200) {
        print("Response Body: ${response.body}");
        final decodedResponse = jsonDecode(response.body);

// Debugging the raw response
        return jsonDecode(response.body); // Decode the JSON data
      } else {
        throw Exception('Failed to load posts');
      }
    } catch (e) {
      throw Exception('Error fetching data: $e');
    }
  }
}
