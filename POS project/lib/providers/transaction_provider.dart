import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';
import '../services/blockchain_service.dart';

class TransactionProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService.instance;
  final BlockchainService _blockchainService = BlockchainService();
  
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  Transaction? _currentTransaction;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  Transaction? get currentTransaction => _currentTransaction;

  List<Transaction> get pendingTransactions =>
      _transactions.where((t) => t.status == TransactionStatus.pending).toList();

  List<Transaction> get confirmedTransactions =>
      _transactions.where((t) => t.status == TransactionStatus.confirmed).toList();

  double get totalRevenue => confirmedTransactions
      .fold(0.0, (sum, transaction) => sum + transaction.amount);

  Future<void> loadTransactions(String merchantId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _transactions = await _dbService.getAllTransactions(merchantId);
    } catch (e) {
      debugPrint('Error loading transactions: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTransaction(Transaction transaction) async {
    try {
      await _dbService.insertTransaction(transaction);
      _transactions.insert(0, transaction);
      _currentTransaction = transaction;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error creating transaction: $e');
      return false;
    }
  }

  Future<bool> updateTransactionStatus({
    required String transactionId,
    required TransactionStatus status,
    String? txHash,
    int? blockNumber,
  }) async {
    try {
      final index = _transactions.indexWhere((t) => t.id == transactionId);
      if (index == -1) return false;

      final updatedTransaction = _transactions[index].copyWith(
        status: status,
        txHash: txHash,
        blockNumber: blockNumber,
        confirmedAt: status == TransactionStatus.confirmed ? DateTime.now() : null,
      );

      await _dbService.updateTransaction(updatedTransaction);
      _transactions[index] = updatedTransaction;
      
      if (_currentTransaction?.id == transactionId) {
        _currentTransaction = updatedTransaction;
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error updating transaction: $e');
      return false;
    }
  }

  Future<bool> verifyTransaction(String txHash) async {
    try {
      return await _blockchainService.verifyTransaction(txHash);
    } catch (e) {
      debugPrint('Error verifying transaction: $e');
      return false;
    }
  }

  void monitorTransaction(String transactionId, String txHash) {
    _blockchainService.monitorTransaction(txHash).listen(
      (isConfirmed) {
        if (isConfirmed) {
          updateTransactionStatus(
            transactionId: transactionId,
            status: TransactionStatus.confirmed,
            txHash: txHash,
          );
        }
      },
      onError: (error) {
        debugPrint('Transaction monitoring error: $error');
        updateTransactionStatus(
          transactionId: transactionId,
          status: TransactionStatus.failed,
        );
      },
    );
  }

  List<Transaction> getTransactionsByDateRange(DateTime start, DateTime end) {
    return _transactions.where((t) {
      return t.createdAt.isAfter(start) && t.createdAt.isBefore(end);
    }).toList();
  }

  Map<String, double> getRevenueByDate() {
    final Map<String, double> revenueMap = {};
    
    for (var transaction in confirmedTransactions) {
      final dateKey = '${transaction.createdAt.year}-${transaction.createdAt.month}-${transaction.createdAt.day}';
      revenueMap[dateKey] = (revenueMap[dateKey] ?? 0) + transaction.amount;
    }
    
    return revenueMap;
  }

  @override
  void dispose() {
    _blockchainService.dispose();
    super.dispose();
  }
}
