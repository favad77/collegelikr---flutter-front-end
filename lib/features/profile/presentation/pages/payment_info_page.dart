import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/entities/invoice_info_entity.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';
import '../widgets/add_bank_account_sheet.dart';
import '../widgets/bank_account_card.dart';

class PaymentInfoPage extends StatelessWidget {
  const PaymentInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc()..add(const ProfileRequested()),
      child: const _PaymentInfoView(),
    );
  }
}

class _PaymentInfoView extends StatefulWidget {
  const _PaymentInfoView();

  @override
  State<_PaymentInfoView> createState() => _PaymentInfoViewState();
}

class _PaymentInfoViewState extends State<_PaymentInfoView> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  ProfileLoaded? _lastLoaded;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.coolOffWhite,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.black,
        elevation: 0.5,
        title: Text('Payment Info', style: AppTextStyles.header.copyWith(fontSize: 18)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.navyBlue,
          unselectedLabelColor: AppColors.darkGrey,
          indicatorColor: AppColors.navyBlue,
          labelStyle: AppTextStyles.bodyBold,
          tabs: const [Tab(text: 'Bank Account'), Tab(text: 'Invoice Info')],
        ),
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileLoaded) {
            _lastLoaded = state;
          } else if (state is BankAccountSaveSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is InvoiceInfoSaveSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invoice info saved.')));
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.errorRed),
            );
          }
        },
        builder: (context, state) {
          final loaded = state is ProfileLoaded ? state : _lastLoaded;
          if (loaded == null) {
            return const Center(child: CircularProgressIndicator(color: AppColors.navyBlue));
          }
          return TabBarView(
            controller: _tabController,
            children: [
              _buildBankTab(context, loaded),
              _InvoiceInfoForm(initial: loaded.invoiceInfo),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBankTab(BuildContext context, ProfileLoaded loaded) {
    final bloc = context.read<ProfileBloc>();
    return Column(
      children: [
        Expanded(
          child: loaded.bankAccounts.isEmpty
              ? const EmptyState(message: 'No bank accounts', icon: Icons.account_balance_outlined)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  itemCount: loaded.bankAccounts.length,
                  itemBuilder: (context, index) {
                    final account = loaded.bankAccounts[index];
                    return BankAccountCard(
                      account: account,
                      onSetPrimary: () => bloc.add(BankAccountSetPrimary(account.id)),
                      onDelete: () => bloc.add(BankAccountDeleted(account.id)),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: AppPrimaryButton(
            label: 'Add Bank Account',
            icon: SvgPicture.asset(
              'assets/icons/figma/circle_plus.svg',
              width: 18,
              height: 18,
              colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
            ),
            onPressed: () => showAddBankAccountSheet(context, onAdd: (account) => bloc.add(BankAccountAdded(account))),
          ),
        ),
      ],
    );
  }
}

class _InvoiceInfoForm extends StatefulWidget {
  const _InvoiceInfoForm({this.initial});

  final InvoiceInfoEntity? initial;

  @override
  State<_InvoiceInfoForm> createState() => _InvoiceInfoFormState();
}

class _InvoiceInfoFormState extends State<_InvoiceInfoForm> {
  final _legalNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _gstController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial != null) {
      _legalNameController.text = initial.legalName;
      _addressController.text = initial.addressLine;
      _pincodeController.text = initial.pincode;
      _cityController.text = initial.city;
      _stateController.text = initial.state;
      _gstController.text = initial.gstNumber ?? '';
    }
  }

  @override
  void dispose() {
    _legalNameController.dispose();
    _addressController.dispose();
    _pincodeController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _gstController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listenWhen: (_, current) => current is PincodeResolved,
      listener: (context, state) {
        if (state is PincodeResolved) {
          _cityController.text = state.city;
          _stateController.text = state.state;
        }
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppTextField(label: 'Legal / Business Name', controller: _legalNameController),
          const SizedBox(height: 16),
          AppTextField(label: 'Address', controller: _addressController, maxLines: 2),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Pincode',
            controller: _pincodeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) {
              if (v.length == 6) context.read<ProfileBloc>().add(PincodeEntered(v));
            },
          ),
          const SizedBox(height: 16),
          AppTextField(label: 'City', controller: _cityController, readOnly: true, enabled: false),
          const SizedBox(height: 16),
          AppTextField(label: 'State', controller: _stateController, readOnly: true, enabled: false),
          const SizedBox(height: 16),
          AppTextField(label: 'GST Number (Optional)', controller: _gstController),
          const SizedBox(height: 24),
          AppPrimaryButton(
            label: 'Save Invoice Info',
            onPressed: () => context.read<ProfileBloc>().add(InvoiceInfoSaved(InvoiceInfoEntity(
                  legalName: _legalNameController.text.trim(),
                  addressLine: _addressController.text.trim(),
                  pincode: _pincodeController.text.trim(),
                  city: _cityController.text.trim(),
                  state: _stateController.text.trim(),
                  gstNumber: _gstController.text.trim().isEmpty ? null : _gstController.text.trim(),
                ))),
          ),
        ],
      ),
    );
  }
}
