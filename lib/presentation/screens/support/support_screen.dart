import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/payment_service.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  int _selectedAmount = 50;
  String _destination = 'platform';
  PaymentProvider _provider = PaymentProvider.stripe;
  final _customController = TextEditingController();
  bool _paying = false;
  final _amounts = [20, 50, 100, 200];

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final amount = _customController.text.isNotEmpty
        ? double.tryParse(_customController.text) ?? _selectedAmount.toDouble()
        : _selectedAmount.toDouble();
    setState(() => _paying = true);
    final ok = await PaymentService().startPayment(
      amount: amount,
      type: _destination,
      provider: _provider,
    );
    if (!mounted) return;
    setState(() => _paying = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'تم فتح بوابة الدفع ($amount DH)' : 'فشل فتح الدفع — اضبط الروابط في PaymentService'),
        backgroundColor: ok ? AppTheme.successColor : AppTheme.errorColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الدعم والدفع')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              children: [
                Icon(Icons.payments_rounded, size: 40, color: AppTheme.primaryColor),
                SizedBox(height: 10),
                Text('ادعم تطوير GoalZone', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text('Stripe · PayPal · CMI — اختياري أيضاً للتبرع الخيري العام', textAlign: TextAlign.center),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('الوجهة', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: const Text('دعم المنصة'), selected: _destination == 'platform', onSelected: (_) => setState(() => _destination = 'platform')),
            ChoiceChip(label: const Text('تبرع خيري عام'), selected: _destination == 'charity', onSelected: (_) => setState(() => _destination = 'charity')),
          ]),
          const SizedBox(height: 16),
          const Text('طريقة الدفع', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: const Text('Stripe'), selected: _provider == PaymentProvider.stripe, onSelected: (_) => setState(() => _provider = PaymentProvider.stripe)),
            ChoiceChip(label: const Text('PayPal'), selected: _provider == PaymentProvider.paypal, onSelected: (_) => setState(() => _provider = PaymentProvider.paypal)),
            ChoiceChip(label: const Text('CMI'), selected: _provider == PaymentProvider.cmi, onSelected: (_) => setState(() => _provider = PaymentProvider.cmi)),
          ]),
          const SizedBox(height: 16),
          const Text('المبلغ (DH)', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _amounts
                .map((a) => ChoiceChip(
                      label: Text('$a'),
                      selected: _selectedAmount == a && _customController.text.isEmpty,
                      onSelected: (_) => setState(() {
                        _selectedAmount = a;
                        _customController.clear();
                      }),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _customController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'مبلغ مخصص', suffixText: 'DH'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _paying ? null : _pay,
            icon: _paying
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.lock_outline),
            label: Text(_paying ? '...' : 'ادفع الآن'),
          ),
        ],
      ),
    );
  }
}
