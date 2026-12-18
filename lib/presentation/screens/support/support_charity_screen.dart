import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';

class SupportAndCharityScreen extends StatefulWidget {
  const SupportAndCharityScreen({super.key});

  @override
  State<SupportAndCharityScreen> createState() => _SupportAndCharityScreenState();
}

class _SupportAndCharityScreenState extends State<SupportAndCharityScreen> {
  double _selectedAmount = 50;
  final List<double> _amounts = [20, 50, 100, 200, 500];
  String _purpose = 'platform'; // platform | charity | both

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('دعم المنصة والأعمال الخيرية')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryColor.withOpacity(0.2), AppTheme.cardColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(Icons.volunteer_activism, size: 48, color: AppTheme.primaryColor),
                  const SizedBox(height: 12),
                  Text('ادعم GoalZone', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(
                    'مساهمتك تساعدنا على تطوير التطبيق ودعم الأعمال الخيرية في المجتمع',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Purpose selection
            Text('وجهة الدعم', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                _PurposeChip(label: 'المنصة', selected: _purpose == 'platform', onTap: () => setState(() => _purpose = 'platform')),
                const SizedBox(width: 8),
                _PurposeChip(label: 'أعمال خيرية', selected: _purpose == 'charity', onTap: () => setState(() => _purpose = 'charity')),
                const SizedBox(width: 8),
                _PurposeChip(label: 'الاثنين', selected: _purpose == 'both', onTap: () => setState(() => _purpose = 'both')),
              ],
            ),
            const SizedBox(height: 24),

            // Amount
            Text('المبلغ (درهم)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _amounts.map((a) {
                final selected = _selectedAmount == a;
                return ChoiceChip(
                  label: Text('${a.toInt()} DH'),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedAmount = a),
                  selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                  labelStyle: TextStyle(color: selected ? AppTheme.primaryColor : AppTheme.textSecondary, fontWeight: FontWeight.w600),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text('أو أدخل مبلغاً مخصصاً', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'مثال: 75',
                prefixIcon: Icon(Icons.payments_outlined),
                suffixText: 'DH',
              ),
              onChanged: (v) {
                final val = double.tryParse(v);
                if (val != null && val > 0) setState(() => _selectedAmount = val);
              },
            ),
            const SizedBox(height: 24),

            // Impact info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppTheme.cardColor, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('أين تذهب مساهمتك؟', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _ImpactRow(icon: Icons.cloud_outlined, text: 'خوادم وبيانات رياضية حية'),
                  _ImpactRow(icon: Icons.bug_report_outlined, text: 'تطوير ميزات جديدة وإصلاح الأخطاء'),
                  _ImpactRow(icon: Icons.favorite_outline, text: 'دعم جمعيات خيرية محلية (عند اختيار الأعمال الخيرية)'),
                  _ImpactRow(icon: Icons.school_outlined, text: 'مبادرات رياضية للشباب'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Donate button
            ElevatedButton.icon(
              onPressed: () => _showPaymentSheet(context),
              icon: const Icon(Icons.favorite),
              label: Text('تبرع بـ ${_selectedAmount.toInt()} درهم'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final uri = Uri.parse('https://goalzone.app/support');
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              icon: const Icon(Icons.open_in_new),
              label: const Text('المزيد عن المبادرات الخيرية'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: AppTheme.cardColor),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'شكراً لدعمك 💚\nكل مساهمة، مهما كانت صغيرة، تُحدث فرقاً',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  void _showPaymentSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.textHint, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            Text('اختر طريقة الدفع', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('${_selectedAmount.toInt()} DH — ${_purposeLabel()}', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            _PaymentOption(icon: Icons.phone_android, title: 'Orange Money / inwi money', onTap: () => _confirm(ctx)),
            _PaymentOption(icon: Icons.account_balance_wallet, title: 'CIH / Banque Populaire', onTap: () => _confirm(ctx)),
            _PaymentOption(icon: Icons.credit_card, title: 'بطاقة بنكية', onTap: () => _confirm(ctx)),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _purposeLabel() {
    switch (_purpose) {
      case 'charity': return 'أعمال خيرية';
      case 'both': return 'المنصة + خيرية';
      default: return 'دعم المنصة';
    }
  }

  void _confirm(BuildContext ctx) {
    Navigator.pop(ctx);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('شكراً! سيتم توجيهك لإتمام التبرع بـ ${_selectedAmount.toInt()} DH'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }
}

class _PurposeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PurposeChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppTheme.primaryColor.withOpacity(0.15) : AppTheme.cardColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? AppTheme.primaryColor : Colors.transparent),
          ),
          child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: selected ? AppTheme.primaryColor : AppTheme.textSecondary, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }
}

class _ImpactRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _ImpactRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.primaryColor),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _PaymentOption({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(title),
      trailing: const Icon(Icons.chevron_left),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      tileColor: AppTheme.cardColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
