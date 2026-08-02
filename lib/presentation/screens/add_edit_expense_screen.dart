import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:expense_tracker/core/constants/app_categories.dart';
import 'package:expense_tracker/core/theme/app_theme.dart';
import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/presentation/widgets/category_chip.dart';

/// Used both for "add manually" and "edit existing expense". Also reused
/// (via prefilled fields) as the review-and-edit step after an AI scan —
/// see [ReceiptScanScreen], which pushes to this screen with pre-populated
/// controllers instead of duplicating form UI.
class AddEditExpenseScreen extends StatefulWidget {
  final Expense? existing;

  /// Optional prefill used when arriving from the AI receipt scanner.
  final String? prefillMerchant;
  final double? prefillAmount;
  final DateTime? prefillDate;
  final ExpenseCategory? prefillCategory;
  final ExpenseSource source;

  const AddEditExpenseScreen({
    super.key,
    this.existing,
    this.prefillMerchant,
    this.prefillAmount,
    this.prefillDate,
    this.prefillCategory,
    this.source = ExpenseSource.manual,
  });

  @override
  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _merchantController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late DateTime _date;
  late ExpenseCategory _category;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _merchantController = TextEditingController(
        text: e?.merchant ?? widget.prefillMerchant ?? '');
    _amountController = TextEditingController(
      text: (e?.amount ?? widget.prefillAmount)?.toStringAsFixed(2) ?? '',
    );
    _noteController = TextEditingController(text: e?.note ?? '');
    _date = e?.date ?? widget.prefillDate ?? DateTime.now();
    _category = e?.category ?? widget.prefillCategory ?? ExpenseCategory.others;
  }

  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text.trim());
    final result = widget.existing?.copyWith(
          merchant: _merchantController.text.trim(),
          amount: amount,
          category: _category,
          date: _date,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
        ) ??
        Expense(
          id: const Uuid().v4(),
          merchant: _merchantController.text.trim(),
          amount: amount,
          category: _category,
          date: _date,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
          source: widget.source,
          createdAt: DateTime.now(),
        );

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit expense' : 'Add expense')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.source == ExpenseSource.aiScan)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.aiAccent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.auto_awesome,
                          color: AppTheme.aiAccent, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                          child: Text(
                              'Review the AI-extracted details below before saving.')),
                    ],
                  ),
                ),
              ),
            TextFormField(
              controller: _merchantController,
              decoration: const InputDecoration(labelText: 'Merchant name'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Merchant name is required'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration:
                  const InputDecoration(labelText: 'Amount', prefixText: '₹ '),
              validator: (v) {
                final n = double.tryParse((v ?? '').trim());
                if (n == null) return 'Enter a valid amount';
                if (n <= 0) return 'Amount must be greater than 0';
                return null;
              },
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Date'),
                child: Text(DateFormat.yMMMd().format(_date)),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Category',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ExpenseCategory.values
                  .map((c) => CategoryChip(
                      category: c,
                      selected: c == _category,
                      onTap: () => setState(() => _category = c)))
                  .toList(),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _save, child: const Text('Save expense')),
          ],
        ),
      ),
    );
  }
}
