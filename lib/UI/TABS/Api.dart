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
        throw Exception('Server returned ${response.statusCode}');
      }
    } catch (error) {
      throw Exception('Error fetching posts: $error');
    }
  }
}

class PostService {
  final String baseUrl = "https://hamarahathras.com/wp-json/wp/v2/posts?_embed";

  Uri buildPostsUri({
    int page = 1,
    int perPage = 10,
    String? search,
    int? categoryId,
    int? tagId,
  }) {
    final queryParameters = <String, String>{
      ...Uri.parse(baseUrl).queryParameters,
      'page': page.toString(),
      'per_page': perPage.toString(),
    };
    if (search != null && search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }
    if (categoryId != null) {
      queryParameters['categories'] = categoryId.toString();
    }
    if (tagId != null) {
      queryParameters['tags'] = tagId.toString();
    }
    return Uri.parse(baseUrl).replace(queryParameters: queryParameters);
  }

  Future<List> fetchPosts({
    int page = 1,
    int perPage = 10,
    String? search,
    int? categoryId,
    int? tagId,
  }) async {
    try {
      final uri = buildPostsUri(
        page: page,
        perPage: perPage,
        search: search,
        categoryId: categoryId,
        tagId: tagId,
      );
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
    this.scrollController,
    required this.itemBuilder,
    this.search,
    this.categoryId,
    this.tagId,
    this.bannerBuilder,
    this.adBuilder,
    this.scrollable = false,
    this.maxPosts,
    this.pageSize = 10,
  });

  final ScrollController? scrollController;
  final Widget Function(BuildContext context, dynamic post, int index)
      itemBuilder;
  final Widget Function(BuildContext context)? bannerBuilder;
  final Widget Function(BuildContext context, int index)? adBuilder;
  final String? search;
  final int? categoryId;
  final int? tagId;
  final bool scrollable;
  final int? maxPosts;
  final int pageSize;

  @override
  State<PaginatedPostsList> createState() => _PaginatedPostsListState();
}

class _PaginatedPostsListState extends State<PaginatedPostsList> {
  final PostService _postService = PostService();
  final ScrollController _internalScrollController = ScrollController();
  final List<dynamic> _posts = [];
  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;
  Object? _error;
  int _requestToken = 0;

  ScrollController? get _observedController =>
      widget.scrollController ??
      (widget.scrollable ? _internalScrollController : null);

  @override
  void initState() {
    super.initState();
    _observedController?.addListener(_checkScrollPosition);
    _loadNextPage();
  }

  @override
  void didUpdateWidget(covariant PaginatedPostsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController ||
        oldWidget.scrollable != widget.scrollable) {
      oldWidget.scrollController?.removeListener(_checkScrollPosition);
      _internalScrollController.removeListener(_checkScrollPosition);
      _observedController?.addListener(_checkScrollPosition);
    }
    if (oldWidget.search != widget.search ||
        oldWidget.categoryId != widget.categoryId ||
        oldWidget.tagId != widget.tagId) {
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
    widget.scrollController?.removeListener(_checkScrollPosition);
    _internalScrollController.removeListener(_checkScrollPosition);
    _internalScrollController.dispose();
    super.dispose();
  }

  void _checkScrollPosition() {
    final controller = _observedController;
    if (controller == null || !controller.hasClients || _loading || !_hasMore)
      return;
    final position = controller.position;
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
        categoryId: widget.categoryId,
        tagId: widget.tagId,
      );
      if (!mounted || requestToken != _requestToken) return;
      setState(() {
        _posts.addAll(result.take(requested));
        _page++;
        _hasMore = result.length >= requested &&
            (widget.maxPosts == null || _posts.length < widget.maxPosts!);
        _loading = false;
      });
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _checkScrollPosition(),
      );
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
    // Keep in-feed ads occasional: one ad after each 9 news items.
    final adFrequency = widget.adBuilder == null ? 0 : 9;
    final adCount = adFrequency == 0 ? 0 : (_posts.length - 1) ~/ adFrequency;
    final showFooter = _loading || _error != null;
    final footerIndex = _posts.length + (showBanner ? 1 : 0) + adCount;
    return ListView.builder(
      controller: widget.scrollable
          ? (widget.scrollController ?? _internalScrollController)
          : null,
      shrinkWrap: !widget.scrollable,
      physics: widget.scrollable
          ? const AlwaysScrollableScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      itemCount:
          _posts.length + (showBanner ? 1 : 0) + adCount + (showFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (showBanner && index == 3) return widget.bannerBuilder!(context);
        if (showFooter && index == footerIndex) {
          if (_loading) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: CircularProgressIndicator(color: Colors.red),
              ),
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
        var postIndex = index;
        if (showBanner && index > 3) postIndex--;
        if (adFrequency > 0) {
          final relativeIndex = postIndex + 1;
          if (relativeIndex % (adFrequency + 1) == 0) {
            return widget.adBuilder!(
              context,
              relativeIndex ~/ (adFrequency + 1),
            );
          }
          postIndex -= relativeIndex ~/ (adFrequency + 1);
        }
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
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load posts');
      }
    } catch (e) {
      throw Exception('Error fetching data: $e');
    }
  }
}
