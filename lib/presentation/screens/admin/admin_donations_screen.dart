import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_theme.dart';

class AdminDonationsScreen extends StatelessWidget {
  const AdminDonationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('التبرعات والدعم')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('donations')
            .orderBy('createdAt', descending: true)
            .limit(100)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.volunteer_activism, size: 48, color: AppTheme.primaryColor.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  const Text('لا توجد تبرعات مسجّلة بعد'),
                ],
              ),
            );
          }

          double total = 0;
          for (final d in docs) {
            total += ((d.data() as Map)['amount'] as num?)?.toDouble() ?? 0;
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                color: AppTheme.primaryColor.withOpacity(0.1),
                child: Column(
                  children: [
                    Text('إجمالي التبرعات', style: Theme.of(context).textTheme.bodyMedium),
                    Text('${total.toStringAsFixed(0)} DH',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                            )),
                    Text('${docs.length} عملية', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final data = docs[i].data() as Map<String, dynamic>;
                    return ListTile(
                      leading: const Icon(Icons.favorite, color: AppTheme.primaryColor),
                      title: Text('${data['amount'] ?? 0} DH — ${data['purpose'] ?? ''}'),
                      subtitle: Text(data['email'] ?? data['name'] ?? ''),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
