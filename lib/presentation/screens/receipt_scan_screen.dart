import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:expense_tracker/core/di/injector.dart';
import 'package:expense_tracker/core/theme/app_theme.dart';
import 'package:expense_tracker/domain/entities/expense.dart';
import 'package:expense_tracker/presentation/bloc/receipt_scan/receipt_scan_bloc.dart';
import 'package:expense_tracker/presentation/screens/add_edit_expense_screen.dart';

/// Feature 1 screen. Flow:
/// 1) Pick/capture image -> dispatch ReceiptImageSelected
/// 2) BLoC calls AI, emits scanning -> reviewReady/unreadable/error
/// 3) On reviewReady/unreadable, this screen hands off to
///    AddEditExpenseScreen pre-filled, where the user reviews/edits and
///    the final `Expense` is popped back to HomeScreen for saving.
class ReceiptScanScreen extends StatelessWidget {
  const ReceiptScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ReceiptScanBloc>(),
      child: const _ReceiptScanView(),
    );
  }
}

class _ReceiptScanView extends StatefulWidget {
  const _ReceiptScanView();
  @override
  State<_ReceiptScanView> createState() => _ReceiptScanViewState();
}

class _ReceiptScanViewState extends State<_ReceiptScanView> {
  final _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(
        source: source, imageQuality: 85, maxWidth: 1600);
    if (picked == null || !mounted) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    context
        .read<ReceiptScanBloc>()
        .add(ReceiptImageSelected(bytes, picked.path));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan receipt')),
      body: BlocConsumer<ReceiptScanBloc, ReceiptScanState>(
        listener: (context, state) async {
          if (state.status == ReceiptScanStatus.reviewReady ||
              state.status == ReceiptScanStatus.unreadable) {
            final result = await Navigator.of(context).push<dynamic>(
              MaterialPageRoute(
                builder: (_) => AddEditExpenseScreen(
                  prefillMerchant: state.merchant,
                  prefillAmount: state.amount,
                  prefillDate: state.date,
                  prefillCategory: state.category,
                  source: ExpenseSource.aiScan,
                ),
              ),
            );
            if (context.mounted) Navigator.of(context).pop(result);
          }
        },
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (state.imagePath != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(File(state.imagePath!),
                        height: 220, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 24),
                ],
                if (state.status == ReceiptScanStatus.scanning) ...[
                  const CircularProgressIndicator(color: AppTheme.aiAccent),
                  const SizedBox(height: 16),
                  const Text('Reading your receipt with AI…'),
                ] else if (state.status == ReceiptScanStatus.error) ...[
                  Icon(Icons.error_outline,
                      color: Colors.red.shade400, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    state.errorMessage ?? 'Something went wrong.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 20),
                  _pickButtons(context),
                ] else ...[
                  const Icon(Icons.receipt_long_outlined,
                      size: 64, color: Colors.black26),
                  const SizedBox(height: 16),
                  const Text(
                    'Take a photo of a receipt, or choose one from your gallery.\nAI will extract the merchant, date, amount, and category for you.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 24),
                  _pickButtons(context),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _pickButtons(BuildContext context) {
    return Column(
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.aiAccent.withValues(alpha: 0.1),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
          onPressed: () => _pickImage(ImageSource.camera),
          icon: const Icon(Icons.camera_alt_outlined),
          label: const Text('Capture with camera'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _pickImage(ImageSource.gallery),
          style: OutlinedButton.styleFrom(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Choose from gallery'),
        ),
      ],
    );
  }
}
