import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/section_card.dart';

/// Shown only when the member's profile is incomplete. Collects the
/// member's full name and company/agency name; phone is pre-filled and
/// locked.
class CompleteProfileSection extends StatefulWidget {
  const CompleteProfileSection({
    super.key,
    required this.lockedPhone,
    required this.onSubmit,
  });

  final String lockedPhone;
  final void Function({
    required String fullName,
    String? email,
    required String phone,
    String? companyName,
  })
  onSubmit;

  @override
  State<CompleteProfileSection> createState() => _CompleteProfileSectionState();
}

class _CompleteProfileSectionState extends State<CompleteProfileSection> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  bool get _isFormValid => _nameController.text.trim().length >= 3;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Complete Your Profile',
            style: AppTextStyles.bodyBold.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            'A few more details to unlock all features.',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Full Name',
            controller: _nameController,
            hintText: 'Enter your full name',
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Company / Agency Name (Optional)',
            controller: _companyController,
            hintText: 'Enter company or agency name',
          ),

          const SizedBox(height: 16),

          AppTextField(
            label: 'Phone Number',
            readOnly: true,
            enabled: false,
            controller: TextEditingController(text: widget.lockedPhone),
            suffixIcon: const Icon(
              Icons.lock_outline,
              size: 18,
              color: AppColors.darkGrey,
            ),
          ),
          const SizedBox(height: 20),
          AppPrimaryButton(
            label: 'Submit',
            onPressed: _isFormValid
                ? () => widget.onSubmit(
                    fullName: _nameController.text.trim(),
                    email: null,
                    phone: widget.lockedPhone,
                    companyName: _companyController.text.trim().isEmpty
                        ? null
                        : _companyController.text.trim(),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
