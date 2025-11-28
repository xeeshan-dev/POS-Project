import 'package:flutter/foundation.dart';
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart';
import '../models/transaction.dart' as models;

class BlockchainService {
  late Web3Client _client;
  final String _rpcUrl;
  
  // Default to Ethereum Sepolia testnet
  BlockchainService({String? rpcUrl})
      : _rpcUrl = rpcUrl ?? 'https://sepolia.infura.io/v3/YOUR_INFURA_KEY' {
    _client = Web3Client(_rpcUrl, Client());
  }

  // Get ETH balance
  Future<EtherAmount> getBalance(String address) async {
    try {
      final ethAddress = EthereumAddress.fromHex(address);
      return await _client.getBalance(ethAddress);
    } catch (e) {
      debugPrint('Error getting balance: $e');
      rethrow;
    }
  }

  // Get current gas price
  Future<EtherAmount> getGasPrice() async {
    try {
      return await _client.getGasPrice();
    } catch (e) {
      debugPrint('Error getting gas price: $e');
      rethrow;
    }
  }

  // Send transaction
  Future<String> sendTransaction({
    required Credentials credentials,
    required EthereumAddress to,
    required EtherAmount amount,
    EtherAmount? gasPrice,
    int? maxGas,
  }) async {
    try {
      final txHash = await _client.sendTransaction(
        credentials,
        Transaction(
          to: to,
          value: amount,
          gasPrice: gasPrice,
          maxGas: maxGas,
        ),
        chainId: 11155111, // Sepolia chain ID
      );
      return txHash;
    } catch (e) {
      debugPrint('Error sending transaction: $e');
      rethrow;
    }
  }

  // Get transaction receipt
  Future<TransactionReceipt?> getTransactionReceipt(String txHash) async {
    try {
      return await _client.getTransactionReceipt(txHash);
    } catch (e) {
      debugPrint('Error getting transaction receipt: $e');
      return null;
    }
  }

  // Verify transaction on blockchain
  Future<bool> verifyTransaction(String txHash) async {
    try {
      final receipt = await getTransactionReceipt(txHash);
      return receipt != null && receipt.status == true;
    } catch (e) {
      debugPrint('Error verifying transaction: $e');
      return false;
    }
  }

  // Get transaction details
  Future<TransactionInformation?> getTransactionDetails(String txHash) async {
    try {
      return await _client.getTransactionByHash(txHash);
    } catch (e) {
      debugPrint('Error getting transaction details: $e');
      return null;
    }
  }

  // Monitor transaction status
  Stream<bool> monitorTransaction(String txHash) async* {
    int attempts = 0;
    const maxAttempts = 60; // 5 minutes with 5-second intervals

    while (attempts < maxAttempts) {
      final receipt = await getTransactionReceipt(txHash);
      if (receipt != null) {
        yield receipt.status == true;
        break;
      }
      await Future.delayed(const Duration(seconds: 5));
      attempts++;
    }
  }

  // Get current block number
  Future<int> getBlockNumber() async {
    try {
      return await _client.getBlockNumber();
    } catch (e) {
      debugPrint('Error getting block number: $e');
      rethrow;
    }
  }

  // Estimate gas for transaction
  Future<BigInt> estimateGas({
    required EthereumAddress to,
    required EtherAmount amount,
    EthereumAddress? from,
  }) async {
    try {
      return await _client.estimateGas(
        sender: from,
        to: to,
        value: amount,
      );
    } catch (e) {
      debugPrint('Error estimating gas: $e');
      rethrow;
    }
  }

  // Create wallet from private key
  Credentials credentialsFromPrivateKey(String privateKey) {
    return EthPrivateKey.fromHex(privateKey);
  }

  // Dispose client
  void dispose() {
    _client.dispose();
  }
}
