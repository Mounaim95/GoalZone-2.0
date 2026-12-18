import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_theme.dart';
import 'admin_news_screen.dart';
import 'admin_donations_screen.dart';
import 'admin_users_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة الإدارة — GoalZone'),
        backgroundColor: AppTheme.secondaryColor,
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          _AdminCard(
            icon: Icons.newspaper,
            title: 'إدارة الأخبار',
            color: AppTheme.primaryColor,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminNewsScreen())),
          ),
          _AdminCard(
            icon: Icons.people,
            title: 'المستخدمون',
            color: Colors.blue,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminUsersScreen())),
          ),
          _AdminCard(
            icon: Icons.volunteer_activism,
            title: 'التبرعات',
            color: Colors.orange,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminDonationsScreen())),
          ),
          _AdminCard(
            icon: Icons.settings,
            title: 'إعدادات التطبيق',
            color: Colors.purple,
            onTap: () => _showConfigDialog(context),
          ),
          _AdminCard(
            icon: Icons.bar_chart,
            title: 'إحصائيات',
            color: Colors.teal,
            onTap: () {},
          ),
          _AdminCard(
            icon: Icons.mail_outline,
            title: 'قائمة البريد',
            color: Colors.indigo,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  void _showConfigDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إعدادات التطبيق'),
        content: const Text('وضع الصيانة، الحد الأدنى للإصدار، وغيرها — تُدار من Firestore (admin/config).'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('حسناً')),
        ],
      ),
    );
  }
}

class _AdminCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _AdminCard({required this.icon, required this.title, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.cardColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
