import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

/// Result of a fee-receipt file selection.
class FeeReceiptFile {
  const FeeReceiptFile({required this.name, required this.size});
  final String name;
  final int size;
}

const int _maxFeeReceiptBytes = 5 * 1024 * 1024;
const List<String> _allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];

/// Opens the file picker for a fee receipt (PDF/JPG/PNG, ≤5MB, one file).
/// Returns the picked file's name + size, or null if cancelled/invalid (an
/// error snackbar is shown for invalid selections).
Future<FeeReceiptFile?> pickFeeReceipt(BuildContext context) async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: _allowedExtensions,
  );
  if (result == null || result.files.isEmpty) return null;

  final file = result.files.single;
  if (file.size > _maxFeeReceiptBytes) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File must be 5MB or smaller.')),
      );
    }
    return null;
  }
  return FeeReceiptFile(name: file.name, size: file.size);
}
