import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:fonkhana_link/fonkhana_link.dart';

import '../../../../core/base/base_cubit.dart';
import '../../../../core/base/base_state.dart';
import '../../../../core/domain/failure.dart';
import '../../domain/shop_repository.dart';

/// What the cubit holds changed. Never const: each one draws the screen again.
final class ViewState extends BaseState {
  // ignore: prefer_const_constructors_in_immutables
  ViewState();
}

/// What was asked for is not there, in words.
final class RefusedState extends BaseState {
  // ignore: prefer_const_constructors_in_immutables
  RefusedState(this.words);
  final String words;
}

/// Base of the screens that show the shop's records.
abstract class ShopCubit extends BaseCubit<BaseState> {
  /// Constructor & Data ########################################################
  ShopCubit(this.shop) : super(const LoadingState());

  final ShopRepository shop;
  final _following = <String, StreamSubscription<void>>{};
  final _awaited = <String>{};
  final _arrived = <String>{};
  final _problems = <String, Failure>{};
  final _fields = <TextEditingController>[];

  /// Why there is nothing to show.
  Failure? get problem => _problems.values.firstOrNull;

  /// Whether everything has come that the screen needs.
  bool get isReady => _awaited.isEmpty;

  @override
  Future<void> close() async {
    for (final s in _following.values) {
      await s.cancel();
    }
    for (final f in _fields) {
      f.dispose();
    }
    return super.close();
  }

  /// Event Handlers ############################################################
  void changed() {
    if (!isClosed) emit(ViewState());
  }

  void refuse(String words) => emit(RefusedState(words));

  /// A field that lives here: the router makes the screen again when another
  /// opens over it.
  TextEditingController field([String text = '']) {
    final made = TextEditingController(text: text);
    var before = text;
    made.addListener(() {
      // The cursor moving is not a change.
      if (made.text == before) return;
      before = made.text;
      changed();
    });
    _fields.add(made);
    return made;
  }

  /// APIs & Requests ###########################################################
  /// Shows [from] now and after every change. A later call with the same [name]
  /// replaces it; what it brought before stays on the screen until the new one
  /// comes.
  void follow<T>(
    String name,
    Stream<T> Function(RemoteShop shop) from,
    void Function(T now) take, {
    bool needed = true,
  }) {
    unawaited(_following.remove(name)?.cancel());
    if (needed && !_arrived.contains(name)) _awaited.add(name);
    _following[name] = shop.watch(from).listen((either) {
      either.fold(
        (failure) {
          if (needed) _problems[name] = failure;
          _awaited.remove(name);
        },
        (now) {
          _problems.remove(name);
          _awaited.remove(name);
          _arrived.add(name);
          take(now);
        },
      );
      changed();
    });
  }

  /// Asks something that changes nothing. Null when it could not be told.
  Future<T?> ask<T>(Future<T> Function(RemoteShop shop) what) async {
    final result = await shop.run(what);
    if (isClosed) return null;
    return result.fold((failure) {
      emit(ErrorState(failure: failure));
      return null;
    }, (value) => value);
  }
}
