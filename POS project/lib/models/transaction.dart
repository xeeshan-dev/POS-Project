enum TransactionStatus {
  pending,
  confirmed,
  failed,
  cancelled,
}

enum TransactionType {
  crypto,
  fiat,
}

class Transaction {
  final String id;
  final String merchantId;
  final double amount;
  final String currency;
  final TransactionType type;
  final TransactionStatus status;
  final String? txHash;
  final String? fromAddress;
  final String? toAddress;
  final DateTime createdAt;
  final DateTime? confirmedAt;
  final String? productDetails;
  final int? blockNumber;

  Transaction({
    required this.id,
    required this.merchantId,
    required this.amount,
    required this.currency,
    required this.type,
    required this.status,
    this.txHash,
    this.fromAddress,
    this.toAddress,
    required this.createdAt,
    this.confirmedAt,
    this.productDetails,
    this.blockNumber,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'merchantId': merchantId,
      'amount': amount,
      'currency': currency,
      'type': type.name,
      'status': status.name,
      'txHash': txHash,
      'fromAddress': fromAddress,
      'toAddress': toAddress,
      'createdAt': createdAt.toIso8601String(),
      'confirmedAt': confirmedAt?.toIso8601String(),
      'productDetails': productDetails,
      'blockNumber': blockNumber,
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      merchantId: json['merchantId'],
      amount: json['amount'].toDouble(),
      currency: json['currency'],
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.crypto,
      ),
      status: TransactionStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TransactionStatus.pending,
      ),
      txHash: json['txHash'],
      fromAddress: json['fromAddress'],
      toAddress: json['toAddress'],
      createdAt: DateTime.parse(json['createdAt']),
      confirmedAt: json['confirmedAt'] != null 
          ? DateTime.parse(json['confirmedAt']) 
          : null,
      productDetails: json['productDetails'],
      blockNumber: json['blockNumber'],
    );
  }

  Transaction copyWith({
    TransactionStatus? status,
    String? txHash,
    DateTime? confirmedAt,
    int? blockNumber,
  }) {
    return Transaction(
      id: id,
      merchantId: merchantId,
      amount: amount,
      currency: currency,
      type: type,
      status: status ?? this.status,
      txHash: txHash ?? this.txHash,
      fromAddress: fromAddress,
      toAddress: toAddress,
      createdAt: createdAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      productDetails: productDetails,
      blockNumber: blockNumber ?? this.blockNumber,
    );
  }
}
