import 'package:flutter/material.dart';
import 'package:hathras/Common/wordpress_categories.dart';
import 'package:hathras/Common/wordpress_url.dart';
import 'package:hathras/UI/Home.dart';
import 'package:hathras/UI/Main.dart';

class MyCat extends StatefulWidget {
  const MyCat({super.key, this.onCategorySelected});

  final ValueChanged<int>? onCategorySelected;

  @override
  State<MyCat> createState() => _MyCatState();
}

class _MyCatState extends State<MyCat> {
  late Future<List<WordPressCategory>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = WordPressCategoryService.fetchCategories();
  }

  Future<void> _refresh() async {
    final request = WordPressCategoryService.fetchCategories(refresh: true);
    setState(() => _categoriesFuture = request);
    await request;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      body: FutureBuilder<List<WordPressCategory>>(
        future: _categoriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.red),
            );
          }
          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load categories from the website.'),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () => setState(() {
                      _categoriesFuture =
                          WordPressCategoryService.fetchCategories(
                              refresh: true);
                    }),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final categories = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 24),
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.25,
              ),
              itemBuilder: (context, index) {
                final category = categories[index];
                final rawImageUrl = category.imageUrl.trim();
                final normalizedImageUrl = rawImageUrl.startsWith('//')
                    ? 'https:$rawImageUrl'
                    : rawImageUrl.startsWith('/')
                        ? 'https://hamarahathras.com$rawImageUrl'
                        : rawImageUrl;
                final imageUrl = secureWordPressImageUrl(normalizedImageUrl);
                final parsedImageUrl = Uri.tryParse(imageUrl);
                final hasWordPressImage = parsedImageUrl != null &&
                    (parsedImageUrl.scheme == 'https' ||
                        parsedImageUrl.scheme == 'http') &&
                    parsedImageUrl.host.isNotEmpty &&
                    !imageUrl.toLowerCase().contains('placeholder');
                return Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      final onCategorySelected = widget.onCategorySelected;
                      if (onCategorySelected != null) {
                        onCategorySelected(category.id);
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                Main(initialCategoryId: category.id),
                          ),
                        );
                      }
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        hasWordPressImage
                            ? Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const _CategoryImageFallback(),
                              )
                            : const _CategoryImageFallback(),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.black.withOpacity(0.52),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Center(
                            child: Text(
                              category.name,
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _CategoryImageFallback extends StatelessWidget {
  const _CategoryImageFallback();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB71C1C), Color(0xFFEF5350)],
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
          ),
        ),
      );
}
