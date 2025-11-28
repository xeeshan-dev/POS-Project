class Merchant {
  final String id;
  final String email;
  final String businessName;
  final String walletAddress;
  final DateTime createdAt;
  final bool twoFactorEnabled;

  Merchant({
    required this.id,
    required this.email,
    required this.businessName,
    required this.walletAddress,
    required this.createdAt,
    this.twoFactorEnabled = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'businessName': businessName,
      'walletAddress': walletAddress,
      'createdAt': createdAt.toIso8601String(),
      'twoFactorEnabled': twoFactorEnabled ? 1 : 0,
    };
  }

  factory Merchant.fromJson(Map<String, dynamic> json) {
    return Merchant(
      id: json['id'],
      email: json['email'],
      businessName: json['businessName'],
      walletAddress: json['walletAddress'],
      createdAt: DateTime.parse(json['createdAt']),
      twoFactorEnabled: json['twoFactorEnabled'] == 1,
    );
  }
}
