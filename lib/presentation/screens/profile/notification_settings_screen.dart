import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../../data/repositories/user_repository.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  late Map<String, bool> _settings;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _settings = Map<String, bool>.from(user?.notificationSettings ?? {
      'matchStart': true,
      'goals': true,
      'finalResult': true,
      'news': false,
    });
  }

  Future<void> _save() async {
    final auth = context.read<AuthProvider>();
    if (auth.user == null) return;
    setState(() => _saving = true);
    await UserRepository().updateNotificationSettings(auth.user!.uid, _settings);
    setState(() => _saving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ الإعدادات'), backgroundColor: AppTheme.successColor),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعدادات الإشعارات'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('حفظ'),
          ),
        ],
      ),
      body: ListView(
        children: [
          _SwitchTile(
            title: 'بداية المباراة',
            subtitle: 'إشعار عند صفارة البداية',
            value: _settings['matchStart'] ?? true,
            onChanged: (v) => setState(() => _settings['matchStart'] = v),
          ),
          _SwitchTile(
            title: 'الأهداف',
            subtitle: 'إشعار فوري عند كل هدف',
            value: _settings['goals'] ?? true,
            onChanged: (v) => setState(() => _settings['goals'] = v),
          ),
          _SwitchTile(
            title: 'النتيجة النهائية',
            subtitle: 'إشعار عند انتهاء المباراة',
            value: _settings['finalResult'] ?? true,
            onChanged: (v) => setState(() => _settings['finalResult'] = v),
          ),
          _SwitchTile(
            title: 'الأخبار',
            subtitle: 'أحدث الأخبار الرياضية',
            value: _settings['news'] ?? false,
            onChanged: (v) => setState(() => _settings['news'] = v),
          ),
        ],
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      value: value,
      onChanged: onChanged,
      activeColor: AppTheme.primaryColor,
    );
  }
}
