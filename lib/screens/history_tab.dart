import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/bill_model.dart';
import '../providers/bill_provider.dart';
import '../services/pdf_service.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final billProvider = Provider.of<BillProvider>(context);
    final history = billProvider.bills.where((bill) {
      final q = _searchQuery.toLowerCase();
      return bill.connectionName.toLowerCase().contains(q) ||
          bill.tariffType.toLowerCase().contains(q) ||
          bill.units.toString().contains(q);
    }).toList();

    return Scaffold(
      body: Column(
        children: [
          // Dark Header
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppTheme.headerGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(36),
                bottomRight: Radius.circular(36),
              ),
            ),
            padding: EdgeInsets.fromLTRB(24, statusBarHeight + 20, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      height: 28,
                    ),
                    const SizedBox(width: 8),
                    const Text('Namma ', style: TextStyle(fontSize: 22, color: Colors.white)),
                    const Text('EB', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('TN PowerCalc', style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.6))),
              ],
            ),
          ),

          // Main Viewport
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bill History',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                  ),
                  const SizedBox(height: 12),

                  // Search bar
                  TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search by connection or units...',
                      prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textLight),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, color: AppTheme.textLight),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // History list
                  Expanded(
                    child: billProvider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : history.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade300),
                                    const SizedBox(height: 16),
                                    const Text('No matching bills found', style: TextStyle(color: AppTheme.textLight)),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: history.length,
                                itemBuilder: (context, index) {
                                  final bill = history[index];
                                  return _buildBillCard(bill, billProvider);
                                },
                              ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBillCard(BillModel bill, BillProvider provider) {
    final formattedDate = '${bill.dateTime.day}/${bill.dateTime.month}/${bill.dateTime.year}';
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.premiumShadow,
        border: Border.all(color: Colors.grey.shade100),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                bill.connectionName,
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark, fontSize: 16),
              ),
              Text(
                '₹ ${bill.billAmount.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryNavy, fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${bill.units} Units • ${bill.tariffType}',
                style: const TextStyle(color: AppTheme.textLight, fontSize: 13),
              ),
              Text(
                formattedDate,
                style: const TextStyle(color: AppTheme.textLight, fontSize: 12),
              ),
            ],
          ),
          const Divider(height: 24, thickness: 0.5),

          // Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () => PdfService.downloadOrPrintBill(bill),
                icon: const Icon(Icons.download_rounded, size: 18, color: AppTheme.primaryAccent),
                label: const Text('PDF', style: TextStyle(color: AppTheme.primaryAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
              ),
              TextButton.icon(
                onPressed: () => PdfService.shareBill(bill),
                icon: const Icon(Icons.share_rounded, size: 18, color: AppTheme.textLight),
                label: const Text('Share', style: TextStyle(color: AppTheme.textLight, fontSize: 12)),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
              ),
              TextButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Calculation?'),
                      content: const Text('Are you sure you want to permanently delete this billing record?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            provider.deleteBill(bill.id);
                            Navigator.pop(context);
                          },
                          child: const Text('Delete', style: TextStyle(color: AppTheme.redDanger)),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppTheme.redDanger),
                label: const Text('Delete', style: TextStyle(color: AppTheme.redDanger, fontSize: 12)),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
