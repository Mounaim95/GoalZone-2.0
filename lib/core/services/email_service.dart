import 'package:cloud_firestore/cloud_firestore.dart';

/// Email triggers via Firestore (to be processed by Cloud Functions)
/// or Firebase Auth built-in emails (reset password, verification).
class EmailService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Queue a contact / support email
  Future<void> sendContactEmail({
    required String fromEmail,
    required String name,
    required String subject,
    required String message,
  }) async {
    await _db.collection('mail_queue').add({
      'to': 'support@goalzone.app',
      'from': fromEmail,
      'name': name,
      'subject': subject,
      'message': message,
      'type': 'contact',
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'pending',
    });
  }

  /// Queue donation receipt email
  Future<void> sendDonationReceipt({
    required String toEmail,
    required String name,
    required double amount,
    required String purpose,
  }) async {
    await _db.collection('mail_queue').add({
      'to': toEmail,
      'name': name,
      'type': 'donation_receipt',
      'amount': amount,
      'purpose': purpose,
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'pending',
    });
  }

  /// Queue welcome email after signup
  Future<void> sendWelcomeEmail({
    required String toEmail,
    required String name,
  }) async {
    await _db.collection('mail_queue').add({
      'to': toEmail,
      'name': name,
      'type': 'welcome',
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'pending',
    });
  }
}
