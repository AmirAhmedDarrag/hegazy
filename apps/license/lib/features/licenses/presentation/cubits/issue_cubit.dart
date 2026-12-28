import 'package:flutter/widgets.dart';
import 'package:fonkhana_license_format/fonkhana_license_format.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/base/base_cubit.dart';
import '../../../../core/base/base_state.dart';
import '../../domain/customer.dart';
import '../../domain/license_repository.dart';

@injectable
class IssueCubit extends BaseCubit<BaseState> {
  /// Constructor & Data ########################################################
  IssueCubit(this._repository) : super(const IdleState());

  final LicenseRepository _repository;

  /// The form lives here: the router makes the screen again when another page
  /// opens over it.
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final device = TextEditingController();
  final days = TextEditingController(
    text: '${LicenseRequest.defaultTrialDays}',
  );
  final type = ValueNotifier(LicenseType.trial);
  final endsOn = ValueNotifier<DateTime?>(null);

  @override
  Future<void> close() {
    for (final field in [name, phone, device, days, type, endsOn]) {
      field.dispose();
    }
    return super.close();
  }

  /// Event Handlers ############################################################
  void fill(Customer? customer) {
    if (customer == null) return;
    name.text = customer.name;
    phone.text = customer.phone;
    type.value = LicenseType.month;
    if (customer.current case final license?) {
      device.text = DeviceCode.encode(DeviceCode.decode(license.device));
    }
  }

  /// APIs & Requests ###########################################################
  Future<void> issue(LicenseRequest request) async {
    emit(const LoadingState());
    final result = await runRequest(request: () => _repository.issue(request));
    result.fold((_) {}, (customer) => emit(SuccessState<Customer>(customer)));
  }
}
