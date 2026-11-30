import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hathras/Common/wordpress_categories.dart';
import 'package:hathras/UI/Main.dart';
import 'package:hathras/UI/TABS/FirstTab.dart';
import 'package:hathras/UI/TABS/Yellow_Pages2.dart';
import 'package:hathras/UI/TABS/category_feed.dart';
import 'package:hathras/widgets/responsive_wordpress_webview.dart';
import 'package:url_launcher/url_launcher.dart';

class Home extends StatefulWidget {
  const Home({super.key, this.initialCategoryId});

  final int? initialCategoryId;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with TickerProviderStateMixin {
  late Future<List<WordPressCategory>> _categoriesFuture;
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = WordPressCategoryService.fetchCategories();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  void _ensureTabController(List<WordPressCategory> categories) {
    final length = categories.length + 1; // Home plus the live WordPress terms.
    if (_tabController?.length == length) return;

    var initialIndex = 0;
    final requestedCategory = widget.initialCategoryId;
    if (requestedCategory != null) {
      final categoryIndex = categories.indexWhere(
        (category) => category.id == requestedCategory,
      );
      if (categoryIndex >= 0) initialIndex = categoryIndex + 1;
    }

    _tabController?.dispose();
    _tabController = TabController(
      length: length,
      vsync: this,
      initialIndex: initialIndex,
    );
  }

  Widget _buildCategoryContent(WordPressCategory category) {
    final slug = category.slug.toLowerCase();
    if (category.id == 58 || slug.contains('yellow-page')) {
      return const Yellow_Pages2();
    }
    // The blood donor directory is maintained as a formatted WordPress page.
    // Death announcements are regular posts and should use the native feed.
    if (category.id == 65) {
      return ResponsiveWordPressWebView(
        url: category.link,
        backgroundColor: const Color(0xFFFFEBEE),
      );
    }
    final isBusOrRailTiming = category.id == 55 || category.id == 57;
    return CategoryNewsFeed(
      categoryId: category.id,
      backgroundColor: isBusOrRailTiming ? const Color(0xFFD9ECFF) : null,
    );
  }

  Widget _buildLoadingState() => const Scaffold(
        appBar: CustomAppBar(),
        body: Center(child: CircularProgressIndicator(color: Colors.red)),
      );

  Widget _buildErrorState(Object error) => Scaffold(
        appBar: const CustomAppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not load categories from the website.'),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => setState(() {
                    _categoriesFuture =
                        WordPressCategoryService.fetchCategories(refresh: true);
                  }),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return FutureBuilder<List<WordPressCategory>>(
      future: _categoriesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _buildLoadingState();
        }
        if (snapshot.hasError || snapshot.data == null) {
          return _buildErrorState(
              snapshot.error ?? 'No category data returned.');
        }

        final categories = snapshot.data!;
        _ensureTabController(categories);
        return WillPopScope(
          onWillPop: () async {
            if (_tabController != null && _tabController!.index > 0) {
              _tabController!.animateTo(0);
              return false;
            }
            return await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Exit App'),
                    content: const Text('Do you really want to exit the app?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('No'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Yes'),
                      ),
                    ],
                  ),
                ) ??
                false;
          },
          child: Scaffold(
            appBar: const CustomAppBar(),
            body: Column(
              children: [
                Material(
                  color: isDark ? const Color(0xFF121212) : Colors.white,
                  child: TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    controller: _tabController,
                    indicatorColor: Colors.red,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 0),
                    indicator: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.red, width: 4),
                      ),
                    ),
                    labelColor: isDark ? Colors.redAccent : Colors.red,
                    unselectedLabelColor:
                        isDark ? Colors.white70 : Colors.black87,
                    tabs: [
                      _buildTab('होम', isDark),
                      ...categories
                          .map((category) => _buildTab(category.name, isDark)),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      const MyHome(),
                      ...categories.map(_buildCategoryContent),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTab(String label, bool isDark) => Tab(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
}

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool isBackBtn;
  const CustomAppBar({
    Key? key,
    this.isBackBtn = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.red,
      elevation: 20,
      // leadingWidth: 0,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          if (isBackBtn)
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: const Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: Icon(Icons.arrow_back),
              ),
            ),
          Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            child: Image.asset(
              'Assets/Images/app.png',
              height: (MediaQuery.of(context).size.height) * 0.05,
              color: Colors.white,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () async {
            final Uri url = Uri.parse(
                'https://youtube.com/@hamarahathras?si=EgvPKqu43FC1q_6R');
            if (!await launchUrl(url)) {
              if (kDebugMode) print('Could not launch $url');
            }
          },
          icon: Image.asset(
            'Assets/Images/utube.png',
            height: 25,
            width: 25,
          ),
        ),
        IconButton(
          onPressed: () async {
            final Uri url = Uri.parse(
                'https://www.instagram.com/hamarahathras?igsh=MWVpeWxnbnY1YzdxeQ==');
            if (!await launchUrl(url)) {
              if (kDebugMode) print('Could not launch $url');
            }
          },
          icon: Image.asset(
            'Assets/Images/insta.png',
            height: 25,
            width: 25,
          ),
        ),
        IconButton(
          onPressed: () async {
            final Uri url =
                Uri.parse('https://www.facebook.com/hathrashamaranews');
            if (!await launchUrl(url)) {
              if (kDebugMode) print('Could not launch $url');
            }
          },
          icon: Image.asset(
            'Assets/Images/faceimg.png',
            height: 25,
            width: 25,
          ),
        ),
        IconButton(
          onPressed: () async {
            final Uri url = Uri.parse('https://x.com/Hamara_Hathras?s=08');
            if (!await launchUrl(url)) {
              if (kDebugMode) print('Could not launch $url');
            }
          },
          icon: Image.asset(
            'Assets/Images/x-logo.png',
            height: 25,
            width: 25,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: 10),
      ],
      titleSpacing: -40.0,
      leading: Container(),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
