import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hathras/Common/news_format.dart';
import 'package:hathras/Common/wordpress_url.dart';
import 'package:hathras/UI/Details_News.dart';
import 'package:hathras/widgets/admob/native_ads.dart';

import 'Api.dart';

/// Shared paginated WordPress feed for the app's news category tabs.
class CategoryNewsFeed extends StatefulWidget {
  const CategoryNewsFeed({
    super.key,
    required this.categoryId,
    this.backgroundColor,
  });

  final int categoryId;
  final Color? backgroundColor;

  @override
  State<CategoryNewsFeed> createState() => _CategoryNewsFeedState();
}

class _CategoryNewsFeedState extends State<CategoryNewsFeed> {
  final ScrollController _scrollController = ScrollController();
  int _reloadKey = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _reloadKey++);
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color:
          widget.backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: PaginatedPostsList(
          key: ValueKey('category-${widget.categoryId}-$_reloadKey'),
          scrollController: _scrollController,
          scrollable: true,
          categoryId: widget.categoryId,
          maxPosts: null,
          adBuilder: (context, index) => NativeAdWidget(
            key: ValueKey('category-ad-${widget.categoryId}-$index'),
            height: MediaQuery.sizeOf(context).height * 0.18,
            width: MediaQuery.sizeOf(context).width * 0.9,
          ),
          itemBuilder: _buildPost,
        ),
      ),
    );
  }

  Widget _buildPost(BuildContext context, dynamic post, int index) {
    if (post is! Map) return const SizedBox.shrink();
    final titleData = post['title'];
    final contentData = post['content'];
    final title = stripWordPressHtml(
      titleData is Map ? titleData['rendered'] : titleData,
    );
    final renderedContent =
        contentData is Map ? (contentData['rendered'] ?? '').toString() : '';
    final content = stripWordPressHtml(renderedContent);
    final contentImages = extractWordPressImageUrls(renderedContent);
    final embedded = post['_embedded'];
    final mediaList = embedded is Map ? embedded['wp:featuredmedia'] : null;
    final media =
        mediaList is List && mediaList.isNotEmpty ? mediaList.first : null;
    final imageUrl = media is Map ? (media['source_url'] ?? '').toString() : '';
    final authorList = embedded is Map ? embedded['author'] : null;
    final authorData =
        authorList is List && authorList.isNotEmpty ? authorList.first : null;
    final author = authorData is Map
        ? (authorData['name'] ?? 'Hamara Hathras').toString()
        : 'Hamara Hathras';
    final link = (post['link'] ?? '').toString();
    final published = formatWordPressDate(
      post['date'],
      dateGmt: post['date_gmt'],
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Get.to(
          () => Details_News(
            hleo: link,
            title: title,
            content: content,
            contentImages: contentImages,
            imageUrl: secureWordPressImageUrl(imageUrl),
            author: author,
            time: published,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 14,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            published,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                          ),
                        ),
                      ],
                    ),
                    if (content.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              if (imageUrl.isNotEmpty) ...[
                const SizedBox(width: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    secureWordPressImageUrl(imageUrl),
                    width: 104,
                    height: 96,
                    fit: BoxFit.cover,
                    webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        width: 104,
                        height: 96,
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        alignment: Alignment.center,
                        child: const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 104,
                      height: 96,
                      color:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.image_not_supported_outlined),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
