import 'package:flutter/foundation.dart';
import 'package:web3dart/web3dart.dart';
import 'blockchain_service.dart';
import '../models/wallet.dart' as models;

class WalletService {
  final BlockchainService _blockchainService;

  WalletService(this._blockchainService);

  // Generate new wallet
  Future<models.Wallet> generateWallet(String merchantId) async {
    try {
      final credentials = EthPrivateKey.createRandom(Random.secure());
      final address = await credentials.extractAddress();
      
      return models.Wallet(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        address: address.hex,
        merchantId: merchantId,
        type: models.WalletType.custom,
        privateKey: credentials.privateKey.toString(), // Should be encrypted!
        createdAt: DateTime.now(),
      );
    } catch (e) {
      debugPrint('Error generating wallet: $e');
      rethrow;
    }
  }

  // Import wallet from private key
  models.Wallet importWallet({
    required String merchantId,
    required String privateKey,
    models.WalletType type = models.WalletType.custom,
  }) {
    try {
      final credentials = EthPrivateKey.fromHex(privateKey);
      final address = credentials.address;
      
      return models.Wallet(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        address: address.hex,
        merchantId: merchantId,
        type: type,
        privateKey: privateKey, // Should be encrypted!
        createdAt: DateTime.now(),
      );
    } catch (e) {
      debugPrint('Error importing wallet: $e');
      rethrow;
    }
  }

  // Get wallet balance
  Future<double> getWalletBalance(String address) async {
    try {
      final balance = await _blockchainService.getBalance(address);
      return balance.getValueInUnit(EtherUnit.ether).toDouble();
    } catch (e) {
      debugPrint('Error getting wallet balance: $e');
      return 0.0;
    }
  }

  // Update wallet balance
  Future<models.Wallet> updateWalletBalance(models.Wallet wallet) async {
    final balance = await getWalletBalance(wallet.address);
    return wallet.copyWith(balance: balance);
  }

  // Validate wallet address
  bool isValidAddress(String address) {
    try {
      EthereumAddress.fromHex(address);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Get credentials from wallet
  Credentials getCredentials(models.Wallet wallet) {
    if (wallet.privateKey == null) {
      throw Exception('Wallet does not have private key');
    }
    return _blockchainService.credentialsFromPrivateKey(wallet.privateKey!);
  }

  // Send payment from wallet
  Future<String> sendPayment({
    required models.Wallet fromWallet,
    required String toAddress,
    required double amount,
  }) async {
    try {
      final credentials = getCredentials(fromWallet);
      final to = EthereumAddress.fromHex(toAddress);
      final value = EtherAmount.fromUnitAndValue(
        EtherUnit.ether,
        amount.toString(),
      );

      return await _blockchainService.sendTransaction(
        credentials: credentials,
        to: to,
        amount: value,
      );
    } catch (e) {
      debugPrint('Error sending payment: $e');
      rethrow;
    }
  }

  // Estimate transaction fee
  Future<double> estimateTransactionFee({
    required String toAddress,
    required double amount,
  }) async {
    try {
      final to = EthereumAddress.fromHex(toAddress);
      final value = EtherAmount.fromUnitAndValue(
        EtherUnit.ether,
        amount.toString(),
      );
      
      final gasPrice = await _blockchainService.getGasPrice();
      final gasEstimate = await _blockchainService.estimateGas(
        to: to,
        amount: value,
      );

      final fee = gasPrice.getInWei * gasEstimate;
      return EtherAmount.inWei(fee).getValueInUnit(EtherUnit.ether).toDouble();
    } catch (e) {
      debugPrint('Error estimating fee: $e');
      return 0.0;
    }
  }
}
