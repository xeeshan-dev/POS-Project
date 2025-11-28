import 'package:flutter/foundation.dart';
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart';
import 'dart:convert';

class SmartContractService {
  final Web3Client _client;
  final String _contractAddress;
  final DeployedContract _contract;

  SmartContractService({
    required String rpcUrl,
    required String contractAddress,
    required String contractABI,
  })  : _contractAddress = contractAddress,
        _client = Web3Client(rpcUrl, Client()),
        _contract = DeployedContract(
          ContractAbi.fromJson(contractABI, 'POSPayment'),
          EthereumAddress.fromHex(contractAddress),
        );

  // Process payment through smart contract
  Future<String> processPayment({
    required Credentials credentials,
    required String merchantAddress,
    required double amount,
    required String orderId,
  }) async {
    try {
      final function = _contract.function('processPayment');
      
      final result = await _client.sendTransaction(
        credentials,
        Transaction.callContract(
          contract: _contract,
          function: function,
          parameters: [
            EthereumAddress.fromHex(merchantAddress),
            EtherAmount.fromUnitAndValue(EtherUnit.ether, amount.toString()).getInWei,
            orderId,
          ],
        ),
        chainId: 11155111, // Sepolia testnet
      );

      return result;
    } catch (e) {
      debugPrint('Error processing payment: $e');
      rethrow;
    }
  }

  // Verify payment on smart contract
  Future<bool> verifyPayment(String transactionHash) async {
    try {
      final function = _contract.function('verifyPayment');
      
      final result = await _client.call(
        contract: _contract,
        function: function,
        params: [transactionHash],
      );

      return result.first as bool;
    } catch (e) {
      debugPrint('Error verifying payment: $e');
      return false;
    }
  }

  // Get payment details from smart contract
  Future<Map<String, dynamic>> getPaymentDetails(String orderId) async {
    try {
      final function = _contract.function('getPaymentDetails');
      
      final result = await _client.call(
        contract: _contract,
        function: function,
        params: [orderId],
      );

      return {
        'merchant': (result[0] as EthereumAddress).hex,
        'amount': (result[1] as BigInt).toString(),
        'timestamp': (result[2] as BigInt).toInt(),
        'status': result[3] as bool,
      };
    } catch (e) {
      debugPrint('Error getting payment details: $e');
      return {};
    }
  }

  // Refund payment
  Future<String> refundPayment({
    required Credentials credentials,
    required String orderId,
  }) async {
    try {
      final function = _contract.function('refundPayment');
      
      final result = await _client.sendTransaction(
        credentials,
        Transaction.callContract(
          contract: _contract,
          function: function,
          parameters: [orderId],
        ),
        chainId: 11155111,
      );

      return result;
    } catch (e) {
      debugPrint('Error processing refund: $e');
      rethrow;
    }
  }

  // Get merchant balance from smart contract
  Future<double> getMerchantBalance(String merchantAddress) async {
    try {
      final function = _contract.function('getMerchantBalance');
      
      final result = await _client.call(
        contract: _contract,
        function: function,
        params: [EthereumAddress.fromHex(merchantAddress)],
      );

      final balance = result.first as BigInt;
      return EtherAmount.inWei(balance).getValueInUnit(EtherUnit.ether).toDouble();
    } catch (e) {
      debugPrint('Error getting merchant balance: $e');
      return 0.0;
    }
  }

  // Withdraw funds
  Future<String> withdrawFunds({
    required Credentials credentials,
    required double amount,
  }) async {
    try {
      final function = _contract.function('withdraw');
      
      final result = await _client.sendTransaction(
        credentials,
        Transaction.callContract(
          contract: _contract,
          function: function,
          parameters: [
            EtherAmount.fromUnitAndValue(EtherUnit.ether, amount.toString()).getInWei,
          ],
        ),
        chainId: 11155111,
      );

      return result;
    } catch (e) {
      debugPrint('Error withdrawing funds: $e');
      rethrow;
    }
  }

  // Listen to payment events
  Stream<Map<String, dynamic>> listenToPaymentEvents() {
    final event = _contract.event('PaymentProcessed');
    
    return _client
        .events(FilterOptions.events(contract: _contract, event: event))
        .map((event) => {
              'orderId': event.topics?[1],
              'merchant': event.topics?[2],
              'amount': event.data,
            });
  }

  void dispose() {
    _client.dispose();
  }
}
