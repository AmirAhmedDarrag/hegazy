import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../../../core/base/base_cubit.dart';
import '../../../../core/base/base_state.dart';
import '../../domain/customer.dart';
import '../../domain/license_repository.dart';

final class CustomersState extends BaseState {
  const CustomersState(this.customers);

  final List<Customer> customers;
}

final class BackupReadyState extends BaseState {
  const BackupReadyState(this.text);

  final String text;
}

@injectable
class CustomersCubit extends BaseCubit<BaseState> {
  /// Constructor & Data ########################################################
  CustomersCubit(this._repository) : super(const LoadingState()) {
    _changes = _repository.changes.listen((_) => unawaited(load()));
  }

  final LicenseRepository _repository;
  late final StreamSubscription<void> _changes;

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }

  /// APIs & Requests ###########################################################
  Future<void> load() async {
    final result = await runRequest(request: _repository.customers);
    result.fold((_) {}, (all) => emit(CustomersState(all)));
  }

  Future<void> backup() async {
    final result = await runRequest(request: _repository.backup);
    result.fold((_) {}, (text) => emit(BackupReadyState(text)));
  }
}
