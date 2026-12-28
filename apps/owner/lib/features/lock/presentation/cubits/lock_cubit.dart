import 'dart:async';

import 'package:fonkhana_link/fonkhana_link.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/base/base_cubit.dart';
import '../../../../core/base/base_state.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../shop/domain/shop_repository.dart';
import '../../domain/lock_repository.dart';

enum LockStep {
  /// Nothing is asked for.
  open,

  /// The number, to get in.
  enter,

  /// The number, before it is changed.
  current,

  /// A new one, and once more.
  choose,
  again,

  /// Whether to unpair, by who forgot the number.
  forgot,
}

final class LockState extends BaseState {
  const LockState({
    this.step = LockStep.open,
    this.typed = 0,
    this.wrong,
    this.wait = Duration.zero,
    this.isBusy = false,
  });

  final LockStep step;

  /// How many digits are typed.
  final int typed;

  /// What was wrong with the last number.
  final String? wrong;
  final Duration wait;
  final bool isBusy;

  bool get takesDigits => !isBusy && wait == Duration.zero;
}

/// Asks for the owner's number when the app opens and after it was left.
@injectable
class LockCubit extends BaseCubit<LockState> {
  /// Constructor & Data ########################################################
  LockCubit(this._lock, this._shop) : super(const LockState());

  /// How long the app may be left without asking again.
  static const patience = Duration(minutes: 1);

  final LockRepository _lock;
  final ShopRepository _shop;
  StreamSubscription<void>? _listening;
  Timer? _clock;
  String _typed = '';
  String _first = '';
  DateTime? _leftAt;

  /// Whether the number was given since the app was opened or left.
  bool _isIn = false;
  bool? _wasPaired;

  @override
  Future<void> close() async {
    _clock?.cancel();
    await _listening?.cancel();
    return super.close();
  }

  void _go(LockStep step, {String? wrong}) {
    _typed = '';
    if (!isClosed) emit(LockState(step: step, wrong: wrong, wait: state.wait));
  }

  /// Event Handlers ############################################################
  /// Goes on from here once the splash screen is done.
  void start() {
    _listening ??= _shop.states.listen((_) => unawaited(_look()));
    unawaited(_look());
  }

  /// A phone that shows no shop has nothing to lock.
  Future<void> _look() async {
    final paired = switch (_shop.state.link.stage) {
      LinkStage.starting => null,
      LinkStage.unpaired || LinkStage.cancelled => false,
      _ => true,
    };
    if (paired == null || paired == _wasPaired) return;
    _wasPaired = paired;
    if (paired) return _ask();
    _isIn = false;
    _go(LockStep.open);
    await _lock.clear();
  }

  Future<void> _ask() async {
    if (_isIn) return;
    final isSet = await _lock.isSet();
    if (_wasPaired != true || isClosed) return;
    _go(isSet ? LockStep.enter : LockStep.choose);
    if (isSet) await _hold();
  }

  void left() => _leftAt = DateTime.now();

  void cameBack() {
    final at = _leftAt;
    _leftAt = null;
    if (at == null || !_isIn) return;
    final away = DateTime.now().difference(at);
    if (!away.isNegative && away < patience) return;
    _isIn = false;
    // Closed at once: reading the storage takes a moment.
    _go(LockStep.enter);
    unawaited(_ask());
  }

  void press(int digit) {
    if (!state.takesDigits || _typed.length == LockRepository.length) return;
    _typed += '$digit';
    emit(LockState(step: state.step, typed: _typed.length));
    if (_typed.length == LockRepository.length) unawaited(_done());
  }

  void erase() {
    if (!state.takesDigits || _typed.isEmpty) return;
    _typed = _typed.substring(0, _typed.length - 1);
    emit(LockState(step: state.step, typed: _typed.length));
  }

  void change() => unawaited(() async {
    _go(LockStep.current);
    await _hold();
  }());

  /// Leaves the change as it was, or goes back to asking for the number.
  void back() =>
      _go(state.step == LockStep.forgot ? LockStep.enter : LockStep.open);

  bool get canGoBack =>
      state.step == LockStep.forgot || (_isIn && state.step != LockStep.open);

  void forgot() => _go(LockStep.forgot);

  /// APIs & Requests ###########################################################
  /// Unpairing removes the number with everything else.
  Future<void> forget() async {
    emit(const LockState(step: LockStep.forgot, isBusy: true));
    await _shop.forget();
  }

  Future<void> _done() async {
    final step = state.step;
    final typed = _typed;
    switch (step) {
      case LockStep.enter || LockStep.current:
        emit(LockState(step: step, typed: typed.length, isBusy: true));
        final right = await _lock.opens(typed);
        // It was left, or unpaired, meanwhile.
        if (isClosed || state.step != step) return;
        if (!right) {
          _go(step, wrong: l10n.lockWrong);
          return _hold();
        }
        _isIn = true;
        _go(step == LockStep.enter ? LockStep.open : LockStep.choose);
      case LockStep.choose:
        _first = typed;
        _go(LockStep.again);
      case LockStep.again:
        if (typed != _first) {
          return _go(LockStep.choose, wrong: l10n.lockDifferent);
        }
        emit(LockState(step: step, typed: typed.length, isBusy: true));
        await _lock.choose(typed);
        if (isClosed || state.step != step) return;
        _isIn = true;
        _go(LockStep.open);
      case LockStep.open || LockStep.forgot:
    }
  }

  /// Counts down while nothing may be tried.
  Future<void> _hold() async {
    final wait = await _lock.wait();
    _clock?.cancel();
    if (isClosed) return;
    emit(LockState(step: state.step, wrong: state.wrong, wait: wait));
    if (wait == Duration.zero) return;
    _clock = Timer.periodic(const Duration(seconds: 1), (clock) {
      final left = state.wait - const Duration(seconds: 1);
      if (left <= Duration.zero) clock.cancel();
      emit(
        LockState(
          step: state.step,
          wait: left.isNegative ? Duration.zero : left,
          wrong: left <= Duration.zero ? null : state.wrong,
        ),
      );
    });
  }
}
