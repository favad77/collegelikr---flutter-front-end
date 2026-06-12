import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Displays sensitive PII (Aadhaar, PAN, bank account, etc.) in masked form
/// by default. Tapping the eye icon reveals the [fullValue] for 10 seconds,
/// after which it automatically re-masks.
///
/// Per SECURITY.md this would normally be gated behind a biometric prompt;
/// that is out of scope for the UI-only build, so reveal is a plain tap.
class MaskedDataTile extends StatefulWidget {
  const MaskedDataTile({
    super.key,
    required this.label,
    required this.maskedValue,
    required this.fullValue,
  });

  final String label;
  final String maskedValue;
  final String fullValue;

  @override
  State<MaskedDataTile> createState() => _MaskedDataTileState();
}

class _MaskedDataTileState extends State<MaskedDataTile> {
  bool _revealed = false;
  Timer? _hideTimer;

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _toggleReveal() {
    _hideTimer?.cancel();
    setState(() => _revealed = !_revealed);
    if (_revealed) {
      _hideTimer = Timer(const Duration(seconds: 10), () {
        if (mounted) setState(() => _revealed = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label.toUpperCase(), style: AppTextStyles.label),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                _revealed ? widget.fullValue : widget.maskedValue,
                style: AppTextStyles.bodyBold,
              ),
            ),
            IconButton(
              onPressed: _toggleReveal,
              icon: Icon(
                _revealed ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: AppColors.darkGrey,
                size: 20,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
