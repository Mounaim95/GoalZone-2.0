import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../theme/app_theme.dart';

class UpdateService {
  /// Simulated remote version — in production read from Firestore admin/config
  static const remoteVersion = '1.2.0';
  static const remoteNotes = '• بث مباشر أوضح\n• توصيات ذكية\n• تحسينات AI\n• إصلاح الأخطاء';

  static List<int> _parse(String v) =>
      v.split('.').map((e) => int.tryParse(e) ?? 0).toList();

  static bool isUpdateAvailable() {
    final cur = _parse(AppConstants.appVersion);
    final rem = _parse(remoteVersion);
    for (var i = 0; i < 3; i++) {
      final c = i < cur.length ? cur[i] : 0;
      final r = i < rem.length ? rem[i] : 0;
      if (r > c) return true;
      if (r < c) return false;
    }
    return false;
  }

  static Future<void> showIfNeeded(BuildContext context) async {
    if (!isUpdateAvailable()) return;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: const Text('تحديث متوفر'),
        content: Text('الإصدار $remoteVersion\n\n$remoteNotes'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('لاحقاً')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('تحديث'),
          ),
        ],
      ),
    );
  }
}
