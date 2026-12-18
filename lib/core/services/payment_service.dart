import 'package:url_launcher/url_launcher.dart';
import '../../data/local/sql_database.dart';

enum PaymentProvider { stripe, paypal, cmi }

class PaymentService {
  // Replace with your real payment links / backend endpoints in production
  static const stripePaymentLink = 'https://buy.stripe.com/test_YOUR_LINK';
  static const paypalMe = 'https://paypal.me/YourGoalZone/';
  // CMI (Morocco) typically needs a backend to generate payment form

  Future<bool> startPayment({
    required double amount,
    required String type, // platform | charity
    PaymentProvider provider = PaymentProvider.stripe,
  }) async {
    await SqlDatabase.logDonation(amount, type, 'pending');

    Uri? uri;
    switch (provider) {
      case PaymentProvider.stripe:
        uri = Uri.parse(stripePaymentLink);
        break;
      case PaymentProvider.paypal:
        uri = Uri.parse('$paypalMe$amount');
        break;
      case PaymentProvider.cmi:
        // Production: call your backend to get CMI redirect URL
        uri = Uri.parse('https://payment.cmi.co.ma');
        break;
    }

    try {
      if (await canLaunchUrl(uri)) {
        final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
        // Opening a checkout page is not proof of payment. Only a verified
        // provider webhook/backend confirmation may mark a donation successful.
        return ok;
      }
    } catch (_) {}
    await SqlDatabase.logDonation(amount, type, 'failed');
    return false;
  }
}
