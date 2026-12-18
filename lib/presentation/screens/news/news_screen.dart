import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  String _selectedCategory = 'الكل';

  final List<Map<String, String>> _news = [
    {
      'title': 'ليفربول يتصدر الدوري الإنجليزي بعد فوز درامي',
      'category': 'كرة القدم',
      'time': 'منذ ساعتين',
      'image': '⚽',
    },
    {
      'title': 'ريال مدريد يعلن عن صفقة مدوية في سوق الانتقالات',
      'category': 'كرة القدم',
      'time': 'منذ 3 ساعات',
      'image': '🔄',
    },
    {
      'title': 'نتائج مثيرة في الدوري الأمريكي لكرة السلة',
      'category': 'كرة السلة',
      'time': 'منذ 4 ساعات',
      'image': '🏀',
    },
    {
      'title': 'فيرشتابن يحسم سباق جائزة أبوظبي الكبرى',
      'category': 'فورمولا 1',
      'time': 'منذ 5 ساعات',
      'image': '🏎️',
    },
    {
      'title': 'نهائي مثير في بطولة ويمبلدون للتنس',
      'category': 'التنس',
      'time': 'منذ 6 ساعات',
      'image': '🎾',
    },
    {
      'title': 'تحليل: كيف أصبح مانشستر سيتي الأقوى دفاعياً؟',
      'category': 'تحليلات',
      'time': 'منذ 8 ساعات',
      'image': '📊',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الأخبار'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Categories
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: ['الكل', 'كرة القدم', 'كرة السلة', 'التنس', 'فورمولا 1', 'تحليلات']
                  .map((cat) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: _selectedCategory == cat,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = cat),
                          selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                          labelStyle: TextStyle(
                            color: _selectedCategory == cat
                                ? AppTheme.primaryColor
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),

          // News List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _news.length,
              itemBuilder: (context, index) {
                final news = _news[index];
                return _NewsCard(news: news, isFeatured: index == 0);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  final Map<String, String> news;
  final bool isFeatured;

  const _NewsCard({required this.news, this.isFeatured = false});

  @override
  Widget build(BuildContext context) {
    if (isFeatured) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Center(
                child: Text(news['image']!, style: const TextStyle(fontSize: 64)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          news['category']!,
                          style: const TextStyle(
                            color: AppTheme.primaryColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        news['time']!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    news['title']!,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(news['image']!, style: const TextStyle(fontSize: 32)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  news['category']!,
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  news['title']!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  news['time']!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
