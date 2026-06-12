import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';
import '../widgets/profile_avatar.dart';

class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc()..add(const ProfileRequested()),
      child: const _EditProfileView(),
    );
  }
}

class _EditProfileView extends StatefulWidget {
  const _EditProfileView();

  @override
  State<_EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<_EditProfileView> {
  final _nameController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _companyController = TextEditingController();
  bool _sameAsPhone = false;
  bool _initialised = false;

  @override
  void dispose() {
    _nameController.dispose();
    _whatsappController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  void _hydrate(ProfileLoaded state) {
    if (_initialised) return;
    _nameController.text = state.profile.fullName;
    _whatsappController.text = state.profile.whatsappNumber ?? '';
    _companyController.text = state.profile.companyName ?? '';
    _initialised = true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      appBar: AppBar(
        title: Text('Edit Profile', style: AppTextStyles.header.copyWith(fontSize: 18)),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
        elevation: 0.5,
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileUpdateSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated.')));
            Navigator.of(context).pop();
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.errorRed),
            );
          }
        },
        builder: (context, state) {
          if (state is! ProfileLoaded) {
            return const Center(child: CircularProgressIndicator(color: AppColors.navyBlue));
          }
          _hydrate(state);
          final profile = state.profile;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Stack(
                  children: [
                    ProfileAvatar(name: profile.fullName, imageUrl: profile.profileImageUrl, radius: 44),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: InkWell(
                        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Image picker (mock)')),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(color: AppColors.navyBlue, shape: BoxShape.circle),
                          child: SvgPicture.asset(
                            'assets/icons/figma/camera.svg',
                            width: 16,
                            height: 16,
                            colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AppTextField(label: 'Full Name', controller: _nameController),
              const SizedBox(height: 16),
              _LockedField(label: 'Member ID', value: profile.memberId, showCopy: true),
              const SizedBox(height: 16),
              if (profile.isEmailVerified)
                _LockedField(label: 'Email (Verified)', value: profile.email ?? '—')
              else
                AppTextField(label: 'Email', hintText: 'Add email', keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 16),
              if (profile.isPhoneVerified)
                _LockedField(label: 'Phone (Verified)', value: profile.phone ?? '—')
              else
                AppTextField(label: 'Phone', hintText: 'Add phone', keyboardType: TextInputType.phone),
              const SizedBox(height: 16),
              AppTextField(
                label: 'WhatsApp Number',
                controller: _whatsappController,
                keyboardType: TextInputType.phone,
                enabled: !_sameAsPhone,
              ),
              Row(
                children: [
                  Checkbox(
                    value: _sameAsPhone,
                    activeColor: AppColors.navyBlue,
                    onChanged: (v) => setState(() {
                      _sameAsPhone = v ?? false;
                      if (_sameAsPhone) _whatsappController.text = profile.phone ?? '';
                    }),
                  ),
                  Text('Same as phone number', style: AppTextStyles.caption),
                ],
              ),
              const SizedBox(height: 8),
              AppTextField(label: 'Company Name (Optional)', controller: _companyController),
              const SizedBox(height: 24),
              AppPrimaryButton(
                label: 'Save Changes',
                onPressed: () => context.read<ProfileBloc>().add(ProfileUpdateSubmitted(
                      fullName: _nameController.text.trim(),
                      whatsappNumber: _whatsappController.text.trim(),
                      companyName: _companyController.text.trim(),
                    )),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Greyed-out, non-editable field with an optional copy button.
class _LockedField extends StatelessWidget {
  const _LockedField({required this.label, required this.value, this.showCopy = false});

  final String label;
  final String value;
  final bool showCopy;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppTextStyles.label),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.grey,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.outlineGrey),
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/icons/figma/unlock.svg',
                width: 16,
                height: 16,
                colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(value, style: AppTextStyles.inputText.copyWith(color: AppColors.darkGrey))),
              if (showCopy)
                SvgPicture.asset(
                  'assets/icons/figma/clone.svg',
                  width: 16,
                  height: 16,
                  colorFilter: const ColorFilter.mode(AppColors.darkGrey, BlendMode.srcIn),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
