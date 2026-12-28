import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/base/base_screen.dart';
import '../../../../core/base/base_state.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/domain/failure_user_message.dart';
import '../../../../core/overlays/toast_manager.dart';
import '../../../../core/theme/foundations/paddings.dart';
import '../../../../core/widgets/loaders/app_loader.dart';
import '../cubits/shop_cubit.dart';

/// Base of the screens that show the shop's records. It is drawn again whenever
/// something changes.
abstract class ShopScreen<C extends ShopCubit>
    extends BaseScreen<C, BaseState> {
  /// Constructor & Data ########################################################
  const ShopScreen({super.key});

  /// Build Methods #############################################################
  Widget buildReady(BuildContext context, C cubit);

  @override
  Widget buildBody(BuildContext context) => BlocBuilder<C, BaseState>(
    builder: (context, _) {
      final cubit = context.read<C>();
      if (cubit.problem case final failure?) {
        return Center(
          child: Padding(
            padding: AppPaddings.allXl,
            child: Text(failureUserMessage(failure), textAlign: .center),
          ),
        );
      }
      if (!cubit.isReady) return const Center(child: AppLoader());
      return buildReady(context, cubit);
    },
  );

  /// Event Handlers & UI Logic #################################################
  @override
  void onBlocStateChanged(BuildContext context, BaseState state) {
    if (state is RefusedState) getIt<ToastManager>().showError(state.words);
  }
}
