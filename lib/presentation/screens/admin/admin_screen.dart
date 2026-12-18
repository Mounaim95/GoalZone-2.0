import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/news_model.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة الإدارة'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: const [
            Tab(text: 'الأخبار'),
            Tab(text: 'الإحصائيات'),
            Tab(text: 'الإعدادات'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _NewsAdminTab(),
          _StatsAdminTab(),
          _SettingsAdminTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddNewsDialog(context),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('خبر جديد'),
      ),
    );
  }

  void _showAddNewsDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = 'كرة القدم';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('إضافة خبر'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'العنوان'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'الوصف'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: category,
                  items: ['كرة القدم', 'كرة السلة', 'التنس', 'فورمولا 1', 'تحليلات']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => category = v!),
                  decoration: const InputDecoration(labelText: 'التصنيف'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.isEmpty) return;
                final news = NewsModel(
                  id: '',
                  title: titleCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  category: category,
                  publishedAt: DateTime.now(),
                );
                try {
                  await FirebaseFirestore.instance.collection('news').add(news.toMap());
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم نشر الخبر'), backgroundColor: AppTheme.successColor),
                    );
                  }
                } catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('خطأ: $e'), backgroundColor: AppTheme.errorColor),
                    );
                  }
                }
              },
              child: const Text('نشر'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewsAdminTab extends StatelessWidget {
  const _NewsAdminTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('news')
          .orderBy('publishedAt', descending: true)
          .limit(50)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('خطأ: ${snapshot.error}', style: const TextStyle(color: Colors.white70)));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Center(child: Text('لا توجد أخبار بعد', style: TextStyle(color: Colors.white70)));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(color: AppTheme.cardColor, borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                title: Text(data['title'] ?? ''),
                subtitle: Text(data['category'] ?? ''),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppTheme.errorColor),
                  onPressed: () async {
                    await docs[index].reference.delete();
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _StatsAdminTab extends StatelessWidget {
  const _StatsAdminTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _StatTile(title: 'المستخدمون', value: '—', icon: Icons.people),
        _StatTile(title: 'الأخبار المنشورة', value: '—', icon: Icons.newspaper),
        _StatTile(title: 'التبرعات (هذا الشهر)', value: '— DH', icon: Icons.volunteer_activism),
        const SizedBox(height: 16),
        Text(
          'الإحصائيات الحية تُربط بـ Firestore Aggregations / Cloud Functions في الإنتاج.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  const _StatTile({required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppTheme.cardColor, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor),
          const SizedBox(width: 16),
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
          Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primaryColor)),
        ],
      ),
    );
  }
}

class _SettingsAdminTab extends StatelessWidget {
  const _SettingsAdminTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          title: const Text('وضع الصيانة'),
          subtitle: const Text('إخفاء التطبيق مؤقتاً عن المستخدمين'),
          value: false,
          activeColor: AppTheme.primaryColor,
          onChanged: (_) {},
        ),
        const Divider(),
        ListTile(
          title: const Text('الحد الأدنى لإصدار التطبيق'),
          subtitle: const Text('1.0.0'),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () {},
        ),
        ListTile(
          title: const Text('إرسال إشعار عام'),
          subtitle: const Text('لكل المستخدمين عبر FCM Topics'),
          trailing: const Icon(Icons.send),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('يُرسل عبر Firebase Console أو Cloud Functions')),
            );
          },
        ),
      ],
    );
  }
}
