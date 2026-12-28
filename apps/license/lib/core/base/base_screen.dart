import 'package:fonkhana_license/core/domain/failure_user_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../di/injection.dart';
import '../overlays/toast_manager.dart';
import 'base_cubit.dart';
import 'base_state.dart';
import 'screen_options.dart';
import '../theme/extensions/context_extensions.dart';
import '../widgets/app_app_bar.dart';
import '../widgets/app_fade_slide_in.dart';

/// Base screen: [StatefulWidget] generic on [Cubit] and [State].
///
/// Override [onInit] for post-frame setup (e.g. `context.read<C>().load()`).
/// Override [onDispose] to release resources owned by the screen widget.
///
/// When state is [ErrorState], shows [ToastManager] error (same as before).
abstract class BaseScreen<C extends BaseCubit<S>, S extends BaseState>
    extends StatefulWidget {
  const BaseScreen({super.key});

  ScreenOptions get screenOptions;

  Widget buildBody(BuildContext context);

  void onInit(BuildContext context) {}

  void onDispose() {}

  List<Widget> buildAppBarActions(BuildContext context) => [];

  PreferredSizeWidget? buildAppBarBottom(BuildContext context) => null;

  Widget? buildDrawer(BuildContext context) => null;

  Widget? buildBottomBar(BuildContext context) => null;

  Widget? buildFAB(BuildContext context) => null;

  /// Called after built-in handling (e.g. [ErrorState] toast). Override for
  /// [SuccessState] navigation or other cross-cutting reactions.
  void onBlocStateChanged(BuildContext context, S state) {}

  @override
  State<BaseScreen<C, S>> createState() => _BaseScreenState<C, S>();
}

class _BaseScreenState<C extends BaseCubit<S>, S extends BaseState>
    extends State<BaseScreen<C, S>> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onInit(context);
    });
  }

  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: w.screenOptions.statusBarIconsWhite
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: w.screenOptions.statusBarIconsWhite
            ? Brightness.dark
            : Brightness.light,
      ),
      child: Scaffold(
        extendBodyBehindAppBar: w.screenOptions.transparentAppBar,
        extendBody: w.screenOptions.extendedBody,
        appBar: w.screenOptions.showAppBar
            ? AppAppBar(
                options: w.screenOptions,
                actions: w.buildAppBarActions(context),
                bottom: w.buildAppBarBottom(context),
              )
            : null,
        backgroundColor: context.theme.scaffoldBackgroundColor,
        body: BlocListener<C, S>(
          listener: (context, state) {
            if (state is ErrorState) {
              getIt<ToastManager>().showError(
                failureUserMessage(state.failure),
              );
            }
            w.onBlocStateChanged(context, state);
          },
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: AppFadeSlideIn(child: w.buildBody(context)),
          ),
        ),
        drawer: w.buildDrawer(context),
        bottomNavigationBar: w.buildBottomBar(context),
        floatingActionButton: w.buildFAB(context),
        resizeToAvoidBottomInset: w.screenOptions.resizeToAvoidBottomInset,
      ),
    );
  }
}
