import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cashflow_provider.dart';

class AddCashFlowPage extends StatefulWidget {
  final Map<String, dynamic>? cashFlow;

  const AddCashFlowPage({Key? key, this.cashFlow}) : super(key: key);

  @override
  State<AddCashFlowPage> createState() => _AddCashFlowPageState();
}

class _AddCashFlowPageState extends State<AddCashFlowPage> {
  late TextEditingController _categoryController;
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late TextEditingController _dateController;

  String _selectedType = 'income';
  DateTime _selectedDate = DateTime.now();
  final _formKey = GlobalKey<FormState>();

  final List<String> _categories = [
    'Salary',
    'Freelance',
    'Investment',
    'Gift',
    'Other Income',
    'Food',
    'Transportation',
    'Utilities',
    'Entertainment',
    'Shopping',
    'Healthcare',
    'Education',
    'Other Expense',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.cashFlow != null) {
      _categoryController = TextEditingController(text: widget.cashFlow!['category'] ?? '');
      _amountController = TextEditingController(text: widget.cashFlow!['amount'].toString());
      _descriptionController = TextEditingController(text: widget.cashFlow!['description'] ?? '');
      _dateController = TextEditingController(
        text: widget.cashFlow!['date'] != null ? DateFormat('dd/MM/yyyy').format(DateTime.parse(widget.cashFlow!['date'])) : '');
      _selectedType = widget.cashFlow!['type'] ?? 'income';
      _selectedDate = widget.cashFlow!['date'] != null ? DateTime.parse(widget.cashFlow!['date']) : DateTime.now();
    } else {
      _categoryController = TextEditingController();
      _amountController = TextEditingController();
      _descriptionController = TextEditingController();
      _dateController =
          TextEditingController(text: DateFormat('dd/MM/yyyy').format(DateTime.now()));
    }
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  void _handleSave() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = context.read<AuthProvider>();
      final cashflowProvider = context.read<CashFlowProvider>();

      if (authProvider.user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not authenticated')),
        );
        return;
      }

      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
      if (widget.cashFlow != null) {
        // Update mode
        final data = {
          'id': widget.cashFlow!['id'],
          'user_id': 1, // Hardcode user_id = 1
          'type': _selectedType,
          'category': _categoryController.text,
          'amount': double.parse(_amountController.text),
          'description': _descriptionController.text,
          'date': dateStr,
        };
        final success = await cashflowProvider.updateCashFlow(data);
        if (success) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Cash flow updated')),
            );
            Navigator.pop(context);
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(cashflowProvider.error ?? 'Update failed'),
              ),
            );
          }
        }
      } else {
        // Add mode
        final data = {
          'user_id': 1, // Hardcode user_id = 1
          'type': _selectedType,
          'category': _categoryController.text,
          'amount': double.parse(_amountController.text),
          'description': _descriptionController.text,
          'date': dateStr,
        };
        final success = await cashflowProvider.addCashFlow(data);
        if (success) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Cash flow added')),
            );
            Navigator.pop(context);
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(cashflowProvider.error ?? 'Add failed'),
              ),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.cashFlow != null ? 'Edit Cash Flow' : 'Add Cash Flow'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Type Selection
                const Text(
                  'Type',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildTypeButton(
                        label: 'Income',
                        value: 'income',
                        color: Colors.green,
                        onTap: () {
                          setState(() {
                            _selectedType = 'income';
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTypeButton(
                        label: 'Expense',
                        value: 'expense',
                        color: Colors.red,
                        onTap: () {
                          setState(() {
                            _selectedType = 'expense';
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Category
                const Text(
                  'Category',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _categoryController.text.isEmpty
                      ? _categories[0]
                      : _categoryController.text,
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      _categoryController.text = value;
                    }
                  },
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Category is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Amount
                const Text(
                  'Amount',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    prefixText: 'Rp ',
                    hintText: '0',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Amount is required';
                    }
                    if (double.tryParse(value!) == null ||
                        double.parse(value) <= 0) {
                      return 'Amount must be a positive number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Date
                const Text(
                  'Date',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _selectDate,
                  child: TextFormField(
                    controller: _dateController,
                    enabled: false,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.calendar_today),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Description
                const Text(
                  'Description',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Enter description (optional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Save Button
                Consumer<CashFlowProvider>(
                  builder: (context, cashflowProvider, _) {
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            cashflowProvider.isLoading ? null : _handleSave,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        child: cashflowProvider.isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Text(widget.cashFlow != null ? 'Update' : 'Add'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeButton({
    required String label,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isSelected = _selectedType == value;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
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
}
