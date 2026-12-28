import 'package:fonkhana_license_format/fonkhana_license_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/base/base_screen.dart';
import '../../../../core/base/base_state.dart';
import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/paddings.dart';
import '../../../../core/theme/foundations/spacing.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/utils/validation_utils.dart';
import '../../../../core/widgets/buttons/app_outlined_button.dart';
import '../../../../core/widgets/form_fields/app_text_field.dart';
import '../../domain/customer.dart';
import '../cubits/issue_cubit.dart';
import '../widgets/license_words.dart';

/// A license for a new customer, or another one for [customer].
class IssueScreen extends BaseScreen<IssueCubit, BaseState> {
  /// Constructor & Data ########################################################
  const IssueScreen({super.key, this.customer});

  final Customer? customer;

  @override
  ScreenOptions get screenOptions => ScreenOptions(
    title: customer?.name ?? l10n.licenseNew,
    resizeToAvoidBottomInset: true,
  );

  /// Lifecycle Methods #########################################################
  @override
  void onInit(BuildContext context) =>
      context.read<IssueCubit>().fill(customer);

  /// Build Methods #############################################################
  @override
  Widget buildBody(BuildContext context) => SingleChildScrollView(
    padding: AppPaddings.allXl,
    child: Form(
      key: context.read<IssueCubit>().form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          AppTextField(
            hintText: l10n.licenseCustomerName,
            controller: context.read<IssueCubit>().name,
            validator: (v) => ValidationUtils.validateString(v, minLength: 2),
          ),
          AppTextField(
            hintText: l10n.phone,
            controller: context.read<IssueCubit>().phone,
            keyboardType: TextInputType.phone,
          ),
          AppTextField(
            hintText: l10n.licenseDeviceCode,
            controller: context.read<IssueCubit>().device,
            maxLines: 3,
            validator: _checkDevice,
          ),
          AppOutlinedButton(
            label: l10n.licenseScan,
            onPressed: () => _scan(context),
          ),
          Text(l10n.licenseDuration, style: context.textTheme.titleMedium),
          ListenableBuilder(
            listenable: Listenable.merge([
              context.read<IssueCubit>().type,
              context.read<IssueCubit>().endsOn,
            ]),
            builder: (context, _) => _duration(context),
          ),
          BlocBuilder<IssueCubit, BaseState>(
            builder: (context, state) => AppButton(
              label: l10n.licenseIssue,
              isLoading: state is LoadingState,
              onPressed: () => _submit(context),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _duration(BuildContext context) {
    final type = context.read<IssueCubit>().type.value;
    final end = customer?.current?.endsAt;
    final adds =
        end != null &&
        end.isAfter(DateTime.now()) &&
        {
          LicenseType.month,
          LicenseType.quarter,
          LicenseType.year,
        }.contains(type);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final t in LicenseType.values)
              ChoiceChip(
                label: Text(licenseTypeName(t)),
                selected: t == type,
                onSelected: (_) => context.read<IssueCubit>().type.value = t,
              ),
          ],
        ),
        if (type == LicenseType.trial)
          AppTextField(
            hintText: l10n.licenseTrialDays,
            labelText: l10n.licenseTrialDays,
            controller: context.read<IssueCubit>().days,
            keyboardType: TextInputType.number,
            validator: _checkDays,
          ),
        if (type == LicenseType.custom)
          AppOutlinedButton(
            label: switch (context.read<IssueCubit>().endsOn.value) {
              null => l10n.licensePickDay,
              final day => l10n.licenseUntil(licenseDay(day)),
            },
            onPressed: () => _pickDay(context),
          ),
        if (adds)
          Text(l10n.licenseAddsTime, style: context.textTheme.bodyMedium),
      ],
    );
  }

  /// Event Handlers & UI Logic #################################################
  String? _checkDevice(String? value) {
    try {
      DeviceCode.decode(value ?? '');
      return null;
    } on FormatException {
      return l10n.licenseBadDeviceCode;
    }
  }

  String? _checkDays(String? value) {
    final days = int.tryParse(value?.trim() ?? '') ?? 0;
    return days < 1 || days > 365 ? l10n.licenseBadDays : null;
  }

  Future<void> _scan(BuildContext context) async {
    final code = await AppNavigation.push<String>(Routes.scan);
    if (code != null && context.mounted) {
      context.read<IssueCubit>().device.text = code;
    }
  }

  Future<void> _pickDay(BuildContext context) async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 20),
    );
    if (day != null && context.mounted) {
      context.read<IssueCubit>().endsOn.value = day;
    }
  }

  void _submit(BuildContext context) {
    if (!context.read<IssueCubit>().form.currentState!.validate()) return;
    context.read<IssueCubit>().issue(
      LicenseRequest(
        customerId: customer?.id,
        name: context.read<IssueCubit>().name.text,
        phone: context.read<IssueCubit>().phone.text,
        deviceCode: context.read<IssueCubit>().device.text,
        type: context.read<IssueCubit>().type.value,
        trialDays:
            int.tryParse(context.read<IssueCubit>().days.text.trim()) ?? 0,
        endsOn: context.read<IssueCubit>().endsOn.value,
      ),
    );
  }

  @override
  void onBlocStateChanged(BuildContext context, BaseState state) {
    if (state is SuccessState<Customer>) {
      AppNavigation.pushReplacement<void>(Routes.customer, extra: state.data);
    }
  }
}
