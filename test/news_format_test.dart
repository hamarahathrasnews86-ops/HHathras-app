import 'package:flutter_test/flutter_test.dart';
import 'package:hathras/Common/news_format.dart';
import 'package:hathras/UI/TABS/Api.dart';
import 'package:intl/intl.dart';

void main() {
  group('formatWordPressDate', () {
    test('uses the UTC publication date and formats it in device time', () {
      final utcDate = DateTime.utc(2026, 11, 4, 3, 25);

      expect(
        formatWordPressDate(null, dateGmt: utcDate.toIso8601String()),
        DateFormat('dd MMM yyyy, hh:mm a').format(utcDate.toLocal()),
      );
    });

    test('falls back safely when WordPress sends an invalid date', () {
      expect(formatWordPressDate('not-a-date'), 'Date unavailable');
    });
  });

  group('PostService.buildPostsUri', () {
    final service = PostService();

    test('builds category pages with embedded media and pagination values', () {
      final uri = service.buildPostsUri(page: 3, perPage: 10, categoryId: 47);

      expect(uri.path, '/wp-json/wp/v2/posts');
      expect(uri.queryParameters.containsKey('_embed'), isTrue);
      expect(uri.queryParameters['page'], '3');
      expect(uri.queryParameters['per_page'], '10');
      expect(uri.queryParameters['categories'], '47');
      expect(uri.queryParameters.containsKey('tags'), isFalse);
    });

    test('trims search input and preserves tag filtering', () {
      final uri = service.buildPostsUri(
        search: '  hathras  ',
        tagId: 79,
      );

      expect(uri.queryParameters['search'], 'hathras');
      expect(uri.queryParameters['tags'], '79');
      expect(uri.queryParameters['page'], '1');
    });
  });
}
