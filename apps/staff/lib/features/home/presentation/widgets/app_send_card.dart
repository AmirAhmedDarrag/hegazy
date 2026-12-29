import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/base/base_state.dart';
import '../../../../core/domain/failure_user_message.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/tokens/semantic_colors.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../cubits/send_cubit.dart';

/// The user's name, with a button that says whether their work has all reached
/// the computer.
class AppSendCard extends StatelessWidget {
  /// Constructor & Data ########################################################
  const AppSendCard({super.key, required this.title});

  final String title;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => BlocBuilder<SendCubit, BaseState>(
    builder: (context, _) {
      final cubit = context.read<SendCubit>();
      final (words, color) = _outcome(context, cubit);
      return AppSectionCard(
        title: title,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              words,
              style: context.textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
          AppButton.iconLeading(
            label: l10n.sendAsk,
            icon: Icons.cloud_done_outlined,
            isLoading: cubit.isBusy,
            onPressed: cubit.send,
          ),
        ],
      );
    },
  );

  (String, Color) _outcome(BuildContext context, SendCubit cubit) {
    final muted = context.colorScheme.onSurfaceVariant;
    if (cubit.isBusy) return (l10n.sendBusy, muted);
    if (cubit.failure case final failure?) {
      return (failureUserMessage(failure), context.colorScheme.error);
    }
    return switch (cubit.received) {
      null => (l10n.sendHint, muted),
      (:final count, last: final last?) => (
        l10n.sendDone(count, wordsForTime(last)),
        SemanticColors.success,
      ),
      _ => (l10n.sendNone, SemanticColors.success),
    };
  }
}
