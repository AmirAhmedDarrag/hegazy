import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/base/base_cubit.dart';
import '../../../../core/base/base_state.dart';
import '../../domain/license_repository.dart';

@injectable
class ResetCubit extends BaseCubit<BaseState> {
  /// Constructor & Data ########################################################
  ResetCubit(this._repository) : super(const IdleState());

  final LicenseRepository _repository;

  /// The form lives here: the router makes the screen again when another page
  /// opens over it.
  final form = GlobalKey<FormState>();
  final request = TextEditingController();

  @override
  Future<void> close() {
    request.dispose();
    return super.close();
  }

  /// APIs & Requests ###########################################################
  Future<void> answer() async {
    emit(const LoadingState());
    final result = await runRequest(
      request: () => _repository.answerReset(request.text),
    );
    result.fold((_) {}, (code) => emit(SuccessState<String>(code)));
  }
}
