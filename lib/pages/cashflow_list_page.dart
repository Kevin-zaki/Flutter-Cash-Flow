import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/cashflow_provider.dart';
import '../models/cash_flow.dart';
import 'add_cashflow_page.dart';

class CashFlowListPage extends StatefulWidget {
  const CashFlowListPage({Key? key}) : super(key: key);

  @override
  State<CashFlowListPage> createState() => _CashFlowListPageState();
}

class _CashFlowListPageState extends State<CashFlowListPage> {
  String _selectedFilter = 'all'; // all, income, expense

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCashFlows();
    });
  }

  void _loadCashFlows() {
    final cashflowProvider = context.read<CashFlowProvider>();
    cashflowProvider.fetchCashFlows(1); // Hardcode user_id = 1
  }

  @override
  Widget build(BuildContext context) {
    final cashflowProvider = context.watch<CashFlowProvider>();
    
    List<CashFlow> filteredCashFlows;
    if (_selectedFilter == 'all') {
      filteredCashFlows = cashflowProvider.cashFlows;
    } else {
      filteredCashFlows = cashflowProvider.cashFlows
        .where((cf) => cf.type == _selectedFilter)
        .toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cash Flow List'),
        elevation: 0,
      ),
      body: cashflowProvider.isLoading
        ? const Center(child: CircularProgressIndicator())
        : cashflowProvider.error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${cashflowProvider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadCashFlows,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : filteredCashFlows.isEmpty
            ? const Center(
                child: Text('No cash flows found'),
              )
            : SingleChildScrollView(
                child: Column(
                  children: [
                    // Filter buttons
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildFilterButton(
                              label: 'All',
                              value: 'all',
                              onTap: () {
                                setState(() {
                                  _selectedFilter = 'all';
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildFilterButton(
                              label: 'Income',
                              value: 'income',
                              color: Colors.green,
                              onTap: () {
                                setState(() {
                                  _selectedFilter = 'income';
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildFilterButton(
                              label: 'Expense',
                              value: 'expense',
                              color: Colors.red,
                              onTap: () {
                                setState(() {
                                  _selectedFilter = 'expense';
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Cash flow list
                    ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: filteredCashFlows.length,
                      itemBuilder: (context, index) {
                        final cashflow = filteredCashFlows[index];
                        return _buildCashFlowTile(cashflow);
                      },
                    ),
                  ],
                ),
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddCashFlowPage(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterButton({
    required String label,
    required String value,
    Color color = Colors.grey,
    required VoidCallback onTap,
  }) {
    final isSelected = _selectedFilter == value;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.grey[100],
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isSelected ? color : Colors.grey[600],
          ),
        ),
      ),
    );
  }

  Widget _buildCashFlowTile(CashFlow cashflow) {
    final isIncome = cashflow.type == 'income';
    final color = isIncome ? Colors.green : Colors.red;
    final dateStr = DateFormat('dd/MM/yyyy').format(cashflow.date);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isIncome ? Icons.arrow_downward : Icons.arrow_upward,
              color: color,
            ),
          ),
          title: Text(cashflow.category),
          subtitle: Text(dateStr),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Rp${NumberFormat('#,##0').format(cashflow.amount)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              if (cashflow.description != null && cashflow.description!.isNotEmpty)
                Text(
                  cashflow.description!,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
            ],
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddCashFlowPage(
                  cashFlow: {
                    'id': cashflow.id,
                    'type': cashflow.type,
                    'category': cashflow.category,
                    'amount': cashflow.amount,
                    'date': cashflow.date.toString(),
                    'description': cashflow.description,
                  },
                ),
              ),
            );
          },
          onLongPress: () {
            _showDeleteDialog(cashflow.id, 1);
          },
        ),
      ),
    );
  }

  void _showDeleteDialog(int cashflowId, int userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Cash Flow?'),
        content: const Text('Are you sure you want to delete this cash flow?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              final cashflowProvider = context.read<CashFlowProvider>();
              cashflowProvider.deleteCashFlow(cashflowId, userId).then((success) {
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cash flow deleted')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(cashflowProvider.error ?? 'Delete failed'),
                    ),
                  );
                }
              });
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
