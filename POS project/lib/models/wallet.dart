enum WalletType {
  metamask,
  trustWallet,
  coinbase,
  custom,
}

class Wallet {
  final String id;
  final String address;
  final String merchantId;
  final WalletType type;
  final String? privateKey; // Encrypted - NEVER store plain text
  final double balance;
  final String network; // e.g., 'ethereum', 'polygon', 'binance'
  final bool isActive;
  final DateTime createdAt;

  Wallet({
    required this.id,
    required this.address,
    required this.merchantId,
    required this.type,
    this.privateKey,
    this.balance = 0.0,
    this.network = 'ethereum',
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'address': address,
      'merchantId': merchantId,
      'type': type.name,
      'privateKey': privateKey,
      'balance': balance,
      'network': network,
      'isActive': isActive ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'],
      address: json['address'],
      merchantId: json['merchantId'],
      type: WalletType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => WalletType.custom,
      ),
      privateKey: json['privateKey'],
      balance: json['balance']?.toDouble() ?? 0.0,
      network: json['network'] ?? 'ethereum',
      isActive: json['isActive'] == 1,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Wallet copyWith({
    double? balance,
    bool? isActive,
  }) {
    return Wallet(
      id: id,
      address: address,
      merchantId: merchantId,
      type: type,
      privateKey: privateKey,
      balance: balance ?? this.balance,
      network: network,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}
