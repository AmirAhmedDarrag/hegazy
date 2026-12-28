import 'package:injectable/injectable.dart';

import '../../../../core/base/base_cubit.dart';
import '../../../../core/base/base_state.dart';
import '../../domain/license_repository.dart';

/// Opens the app: with its password, or with a key file the first time.
@injectable
class AccessCubit extends BaseCubit<BaseState> {
  /// Constructor & Data ########################################################
  AccessCubit(this._repository) : super(const IdleState());

  final LicenseRepository _repository;

  /// APIs & Requests ###########################################################
  Future<void> unlock(String password) async {
    emit(const LoadingState());
    final result = await runRequest(
      request: () => _repository.unlock(password),
    );
    result.fold((_) {}, (_) => emit(const LoadedState()));
  }

  Future<void> importKey({
    required String file,
    required String filePassword,
    required String newPassword,
  }) async {
    emit(const LoadingState());
    final result = await runRequest(
      request: () => _repository.importKey(
        file: file,
        filePassword: filePassword,
        newPassword: newPassword,
      ),
    );
    result.fold((_) {}, (_) => emit(const LoadedState()));
  }
}
