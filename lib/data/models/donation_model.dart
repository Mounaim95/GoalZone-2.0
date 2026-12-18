class DonationModel {
  final String id;
  final String? userId;
  final String? name;
  final String? email;
  final double amount;
  final String purpose; // platform | charity | both
  final String? paymentMethod;
  final String status; // pending | completed | failed
  final DateTime createdAt;

  DonationModel({
    required this.id,
    this.userId,
    this.name,
    this.email,
    required this.amount,
    required this.purpose,
    this.paymentMethod,
    this.status = 'pending',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'name': name,
        'email': email,
        'amount': amount,
        'purpose': purpose,
        'paymentMethod': paymentMethod,
        'status': status,
        'createdAt': createdAt,
      };
}
