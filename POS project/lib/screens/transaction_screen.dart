import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/wallet_provider.dart';
import '../models/transaction.dart' as models;
import 'package:uuid/uuid.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  models.TransactionStatus? _filterStatus;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: SegmentedButton<models.TransactionStatus?>(
                    segments: const [
                      ButtonSegment(
                        value: null,
                        label: Text('All'),
                      ),
                      ButtonSegment(
                        value: models.TransactionStatus.pending,
                        label: Text('Pending'),
                      ),
                      ButtonSegment(
                        value: models.TransactionStatus.confirmed,
                        label: Text('Confirmed'),
                      ),
                      ButtonSegment(
                        value: models.TransactionStatus.failed,
                        label: Text('Failed'),
                      ),
                    ],
                    selected: {_filterStatus},
                    onSelectionChanged: (Set<models.TransactionStatus?> selection) {
                      setState(() {
                        _filterStatus = selection.first;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<TransactionProvider>(
              builder: (context, provider, child) {
                var transactions = provider.transactions;
                
                if (_filterStatus != null) {
                  transactions = transactions
                      .where((t) => t.status == _filterStatus)
                      .toList();
                }

                if (transactions.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No transactions found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: transactions.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final transaction = transactions[index];
                    return _TransactionCard(transaction: transaction);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNewTransactionDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('New Transaction'),
      ),
    );
  }

  void _showNewTransactionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _NewTransactionDialog(),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final models.Transaction transaction;

  const _TransactionCard({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');

    Color statusColor;
    IconData statusIcon;

    switch (transaction.status) {
      case models.TransactionStatus.confirmed:
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case models.TransactionStatus.pending:
        statusColor = Colors.orange;
        statusIcon = Icons.pending;
        break;
      case models.TransactionStatus.failed:
        statusColor = Colors.red;
        statusIcon = Icons.error;
        break;
      case models.TransactionStatus.cancelled:
        statusColor = Colors.grey;
        statusIcon = Icons.cancel;
        break;
    }

    return Card(
      child: InkWell(
        onTap: () => _showTransactionDetails(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(statusIcon, color: statusColor),
                      const SizedBox(width: 8),
                      Text(
                        '${transaction.amount.toStringAsFixed(4)} ${transaction.currency}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  Chip(
                    label: Text(
                      transaction.status.name.toUpperCase(),
                      style: const TextStyle(fontSize: 12),
                    ),
                    backgroundColor: statusColor.withOpacity(0.2),
                    side: BorderSide.none,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (transaction.productDetails != null)
                Text(
                  transaction.productDetails!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              const SizedBox(height: 4),
              Text(
                dateFormat.format(transaction.createdAt),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              if (transaction.txHash != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.link, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'TX: ${transaction.txHash!.substring(0, 16)}...',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                              fontFamily: 'monospace',
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showTransactionDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Transaction Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailRow('Amount', '${transaction.amount} ${transaction.currency}'),
              _DetailRow('Status', transaction.status.name),
              _DetailRow('Type', transaction.type.name),
              _DetailRow('Date', transaction.createdAt.toString()),
              if (transaction.txHash != null)
                _DetailRow('TX Hash', transaction.txHash!),
              if (transaction.fromAddress != null)
                _DetailRow('From', transaction.fromAddress!),
              if (transaction.toAddress != null)
                _DetailRow('To', transaction.toAddress!),
              if (transaction.blockNumber != null)
                _DetailRow('Block', transaction.blockNumber.toString()),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const Divider(),
        ],
      ),
    );
  }
}

class _NewTransactionDialog extends StatefulWidget {
  const _NewTransactionDialog();

  @override
  State<_NewTransactionDialog> createState() => _NewTransactionDialogState();
}

class _NewTransactionDialogState extends State<_NewTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _amountController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _processTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isProcessing = true);

    try {
      final walletProvider = Provider.of<WalletProvider>(context, listen: false);
      final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
      
      final selectedWallet = walletProvider.selectedWallet;
      if (selectedWallet == null) {
        throw Exception('No wallet selected');
      }

      // Create transaction record
      final transaction = models.Transaction(
        id: const Uuid().v4(),
        merchantId: selectedWallet.merchantId,
        amount: double.parse(_amountController.text),
        currency: 'ETH',
        type: models.TransactionType.crypto,
        status: models.TransactionStatus.pending,
        toAddress: _addressController.text,
        fromAddress: selectedWallet.address,
        createdAt: DateTime.now(),
        productDetails: _descriptionController.text,
      );

      await transactionProvider.createTransaction(transaction);

      // Send payment
      final txHash = await walletProvider.sendPayment(
        toAddress: _addressController.text,
        amount: double.parse(_amountController.text),
      );

      if (txHash != null) {
        // Update transaction with hash and monitor it
        await transactionProvider.updateTransactionStatus(
          transactionId: transaction.id,
          status: models.TransactionStatus.pending,
          txHash: txHash,
        );

        transactionProvider.monitorTransaction(transaction.id, txHash);

        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Transaction initiated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        throw Exception('Failed to send transaction');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Transaction'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount (ETH)',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter amount';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Recipient Address',
                  prefixIcon: Icon(Icons.account_balance_wallet),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter address';
                  }
                  if (!value.startsWith('0x')) {
                    return 'Invalid address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  prefixIcon: Icon(Icons.note),
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isProcessing ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isProcessing ? null : _processTransaction,
          child: _isProcessing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Send'),
        ),
      ],
    );
  }
}
