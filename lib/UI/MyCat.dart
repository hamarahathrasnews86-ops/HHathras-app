import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hathras/Common/wordpress_categories.dart';
import 'package:hathras/UI/Home.dart';
import 'package:hathras/UI/Main.dart';

class MyCat extends StatefulWidget {
  const MyCat({super.key});

  @override
  State<MyCat> createState() => _MyCatState();
}

class _MyCatState extends State<MyCat> {
  late Future<List<WordPressCategory>> _categoriesFuture;

  static const _categoryImages = <int, String>{
    46: 'Assets/Images/hathrasimg.jpg',
    47: 'Assets/Images/sadhabadimg.jpg',
    49: 'Assets/Images/deshvideshimg.jpg',
    50: 'Assets/Images/nearmeimg.jpg',
    51: 'Assets/Images/sikhimg.jpg',
    53: 'Assets/Images/sashni.jpg',
    58: 'Assets/Images/yeloimg.jpg',
    65: 'Assets/Images/blooddonorimg.jpg',
    133: 'Assets/Images/blooddonorimg.jpg',
  };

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
                final image = _categoryImages[category.id] ??
                    'Assets/Images/homeneimg.jpg';
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Get.to(
                    () => Main(initialCategoryId: category.id),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          image,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const ColoredBox(color: Colors.red),
                        ),
                      ),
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
                );
              },
            ),
          );
        },
      ),
    );
  }
}
