import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fonkhana_design/fonkhana_design.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/utils/screen_extensions.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../domain/lock_repository.dart';
import '../cubits/lock_cubit.dart';

/// Takes the owner's number. It lies over every screen, so it has its own keys
/// and asks its questions in place.
class LockPanel extends StatelessWidget {
  /// Constructor & Data ########################################################
  const LockPanel({super.key});

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<LockCubit>();
    final state = cubit.state;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.colorScheme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Material(
        color: context.colorScheme.surface,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppPaddings.allXl,
              child: Column(
                spacing: AppSpacing.lg,
                children: [
                  FonkhanaMark(size: 72.radius, style: MarkStyle.owner),
                  if (state.step == LockStep.forgot)
                    ..._forgot(context, cubit)
                  else
                    ..._number(context, cubit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _forgot(BuildContext context, LockCubit cubit) => [
    Text(l10n.lockForgot, style: context.textTheme.headlineSmall),
    Text(l10n.lockForgotBody, textAlign: .center),
    AppButton(
      label: l10n.lockUnpair,
      isLoading: cubit.state.isBusy,
      onPressed: cubit.forget,
    ),
    AppTextButton(label: l10n.shopBack, onPressed: cubit.back),
  ];

  List<Widget> _number(BuildContext context, LockCubit cubit) {
    final state = cubit.state;
    final seconds = state.wait.inSeconds;
    return [
      Text(
        switch (state.step) {
          LockStep.choose => l10n.lockChoose,
          LockStep.again => l10n.lockAgain,
          LockStep.current => l10n.lockCurrent,
          _ => l10n.lockEnter,
        },
        style: context.textTheme.titleLarge,
        textAlign: .center,
      ),
      Row(
        mainAxisSize: .min,
        spacing: AppSpacing.lg,
        children: [
          for (var i = 0; i < LockRepository.length; i++)
            Container(
              width: 16.radius,
              height: 16.radius,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < state.typed ? context.colorScheme.primary : null,
                border: Border.all(
                  color: context.colorScheme.primary,
                  width: 2,
                ),
              ),
            ),
        ],
      ),
      // Always there, so the keys do not move when it says something.
      Text(
        seconds > 0
            ? l10n.lockWait(
                '\u2066${seconds ~/ 60}:'
                '${'${seconds % 60}'.padLeft(2, '0')}\u2069',
              )
            : state.wrong ??
                  (state.step == LockStep.choose ? l10n.lockChooseHint : ''),
        style: state.wrong != null || seconds > 0
            ? context.textStyles.bodySmallError
            : context.textTheme.bodySmall,
        textAlign: .center,
      ),
      _keys(context, cubit),
      if (state.step == LockStep.enter)
        AppTextButton(label: l10n.lockForgot, onPressed: cubit.forgot)
      else if (cubit.canGoBack)
        AppTextButton(label: l10n.shopBack, onPressed: cubit.back),
    ];
  }

  /// Digits keep their places in every language.
  Widget _keys(BuildContext context, LockCubit cubit) => Directionality(
    textDirection: TextDirection.ltr,
    child: Column(
      spacing: AppSpacing.md,
      children: [
        for (final row in const [
          [1, 2, 3],
          [4, 5, 6],
          [7, 8, 9],
          [null, 0, -1],
        ])
          Row(
            mainAxisSize: .min,
            spacing: AppSpacing.xl,
            children: [
              for (final key in row)
                SizedBox.square(
                  dimension: 64.radius,
                  child: key == null ? null : _key(context, cubit, key),
                ),
            ],
          ),
      ],
    ),
  );

  /// Below zero is erasing.
  Widget _key(BuildContext context, LockCubit cubit, int key) {
    final colors = context.colorScheme;
    final takes = cubit.state.takesDigits;
    final ink = takes ? colors.onSurface : colors.onSurfaceVariant;
    return Semantics(
      button: true,
      enabled: takes,
      child: Material(
        color: key < 0 ? Colors.transparent : colors.surfaceContainerHighest,
        shape: CircleBorder(
          side: key < 0 ? BorderSide.none : BorderSide(color: colors.outline),
        ),
        clipBehavior: .antiAlias,
        child: InkWell(
          onTap: !takes
              ? null
              : key < 0
              ? cubit.erase
              : () => cubit.press(key),
          child: Center(
            child: key < 0
                ? Icon(
                    Icons.backspace_outlined,
                    color: ink,
                    semanticLabel: l10n.lockErase,
                  )
                : Text(
                    '$key',
                    style: context.textTheme.headlineSmall?.copyWith(
                      color: ink,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
