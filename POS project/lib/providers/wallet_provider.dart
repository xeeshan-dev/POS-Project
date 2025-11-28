import 'package:flutter/foundation.dart';
import '../models/wallet.dart';
import '../services/database_service.dart';
import '../services/wallet_service.dart';
import '../services/blockchain_service.dart';

class WalletProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService.instance;
  late final WalletService _walletService;
  
  List<Wallet> _wallets = [];
  Wallet? _selectedWallet;
  bool _isLoading = false;

  WalletProvider() {
    _walletService = WalletService(BlockchainService());
  }

  List<Wallet> get wallets => _wallets;
  Wallet? get selectedWallet => _selectedWallet;
  bool get isLoading => _isLoading;

  double get totalBalance =>
      _wallets.fold(0.0, (sum, wallet) => sum + wallet.balance);

  Future<void> loadWallets(String merchantId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _wallets = await _dbService.getAllWallets(merchantId);
      if (_wallets.isNotEmpty && _selectedWallet == null) {
        _selectedWallet = _wallets.first;
      }
      
      // Update balances
      await refreshBalances();
    } catch (e) {
      debugPrint('Error loading wallets: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshBalances() async {
    try {
      for (int i = 0; i < _wallets.length; i++) {
        final updatedWallet = await _walletService.updateWalletBalance(_wallets[i]);
        _wallets[i] = updatedWallet;
        await _dbService.updateWallet(updatedWallet);
      }
      
      if (_selectedWallet != null) {
        final index = _wallets.indexWhere((w) => w.id == _selectedWallet!.id);
        if (index != -1) {
          _selectedWallet = _wallets[index];
        }
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error refreshing balances: $e');
    }
  }

  Future<bool> addWallet(Wallet wallet) async {
    try {
      await _dbService.insertWallet(wallet);
      _wallets.add(wallet);
      
      if (_selectedWallet == null) {
        _selectedWallet = wallet;
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error adding wallet: $e');
      return false;
    }
  }

  Future<Wallet?> generateNewWallet(String merchantId) async {
    try {
      final wallet = await _walletService.generateWallet(merchantId);
      final success = await addWallet(wallet);
      return success ? wallet : null;
    } catch (e) {
      debugPrint('Error generating wallet: $e');
      return null;
    }
  }

  Future<Wallet?> importWallet({
    required String merchantId,
    required String privateKey,
    WalletType type = WalletType.custom,
  }) async {
    try {
      final wallet = _walletService.importWallet(
        merchantId: merchantId,
        privateKey: privateKey,
        type: type,
      );
      final success = await addWallet(wallet);
      return success ? wallet : null;
    } catch (e) {
      debugPrint('Error importing wallet: $e');
      return null;
    }
  }

  void selectWallet(Wallet wallet) {
    _selectedWallet = wallet;
    notifyListeners();
  }

  Future<String?> sendPayment({
    required String toAddress,
    required double amount,
  }) async {
    if (_selectedWallet == null) {
      debugPrint('No wallet selected');
      return null;
    }

    try {
      final txHash = await _walletService.sendPayment(
        fromWallet: _selectedWallet!,
        toAddress: toAddress,
        amount: amount,
      );
      
      // Refresh balance after sending
      await refreshBalances();
      
      return txHash;
    } catch (e) {
      debugPrint('Error sending payment: $e');
      return null;
    }
  }

  Future<double> estimateFee({
    required String toAddress,
    required double amount,
  }) async {
    try {
      return await _walletService.estimateTransactionFee(
        toAddress: toAddress,
        amount: amount,
      );
    } catch (e) {
      debugPrint('Error estimating fee: $e');
      return 0.0;
    }
  }

  bool isValidAddress(String address) {
    return _walletService.isValidAddress(address);
  }
}
