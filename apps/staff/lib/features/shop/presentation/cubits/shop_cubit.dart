import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:fonkhana_link/fonkhana_link.dart';

import '../../../../core/base/base_cubit.dart';
import '../../../../core/base/base_state.dart';
import '../../../../core/domain/failure.dart';
import '../../../../core/domain/failure_user_message.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../domain/shop_repository.dart';

/// What the cubit holds changed. Never const: each one draws the screen again.
final class ViewState extends BaseState {
  // ignore: prefer_const_constructors_in_immutables
  ViewState();
}

/// What was typed cannot be recorded, and why.
final class RefusedState extends BaseState {
  // ignore: prefer_const_constructors_in_immutables
  RefusedState(this.words);
  final String words;
}

/// The computer recorded it. When [isSure] is false the answer was lost: it is
/// not to be sent again, and the computer tells later what became of it.
final class RecordedState extends BaseState {
  // ignore: prefer_const_constructors_in_immutables
  RecordedState(this.words, {this.isSure = true, this.value});
  final String words;
  final bool isSure;
  final Object? value;
}

/// Base of the screens that work on the shop's records.
abstract class ShopCubit extends BaseCubit<BaseState> {
  /// Constructor & Data ########################################################
  ShopCubit(this.shop) : super(const LoadingState()) {
    _user = shop.state.user;
    _session = shop.states.listen((link) {
      if (link.user == null || identical(link.user, _user)) return;
      _user = link.user;
      changed();
    });
  }

  final ShopRepository shop;
  SignedInUser? _user;
  late final StreamSubscription<LinkState> _session;
  final _following = <String, StreamSubscription<void>>{};
  final _awaited = <String>{};
  final _arrived = <String>{};
  final _problems = <String, Failure>{};
  final _fields = <TextEditingController>[];

  /// Whether something is being recorded now.
  bool isBusy = false;

  /// Why there is nothing to show.
  Failure? get problem => _problems.values.firstOrNull;

  /// Whether the computer has sent everything the screen needs.
  bool get isReady => _awaited.isEmpty;

  bool can(Permission permission) => _user?.can(permission) ?? false;
  SignedInUser? get user => _user;

  @override
  Future<void> close() async {
    await _session.cancel();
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

  /// The amount in [field]; null after saying what is wrong with it. An empty
  /// one is [empty].
  int? amount(TextEditingController field, String label, {int? empty}) {
    if (field.text.trim().isEmpty && empty != null) return empty;
    final typed = parsePounds(field.text);
    if (typed == null) refuse(l10n.shopBadAmount(label));
    return typed;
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

  /// Records [what] once. The screen hears [RecordedState], or the refusal.
  Future<void> record(
    String what,
    Future<Object?> Function(RemoteShop shop) action, {
    String Function(Object? value)? done,
  }) async {
    if (isBusy) return;
    isBusy = true;
    changed();
    final result = await runRequest(
      request: () => shop.run(action),
      showError: false,
    );
    isBusy = false;
    result.fold(
      (failure) {
        final unsure = switch (failure) {
          ShopFailure(error: LinkException(problem: LinkProblem.unsure)) =>
            true,
          _ => false,
        };
        if (isClosed) {
          // For one that is not sure, the connection tells later by itself.
          if (!unsure) shop.tell((what: what, recorded: false));
        } else if (unsure) {
          emit(RecordedState(failureUserMessage(failure), isSure: false));
        } else {
          emit(ErrorState(failure: failure));
        }
      },
      (value) {
        if (isClosed) return shop.tell((what: what, recorded: true));
        emit(
          RecordedState(done?.call(value) ?? l10n.shopDone(what), value: value),
        );
      },
    );
    changed();
  }
}

/// Who pays later: a customer from the list, or a name typed for the first
/// time.
mixin CustomerChoice on ShopCubit {
  List<CustomerDebt> customers = const [];
  CustomerDebt? _chosen;
  late final TextEditingController customerName = field();
  late final TextEditingController customerPhone = field();

  /// Null once the name or the number is changed to another.
  CustomerDebt? get chosen => _chosen;

  Owes get owes =>
      (id: _chosen?.id, name: customerName.text, phone: customerPhone.text);

  void followCustomers() => follow(
    'customers',
    (shop) => shop.watchCustomers(),
    (all) => customers = all,
    needed: false,
  );

  void chooseCustomer(CustomerDebt customer) {
    _chosen = customer;
    customerName.text = customer.name;
    customerPhone.text = customer.phone ?? '';
    changed();
  }

  void customerTyped() {
    final chosen = _chosen;
    if (chosen == null) return;
    if (customerName.text != chosen.name) {
      _chosen = null;
      customerPhone.clear();
    } else if (customerPhone.text.trim() != (chosen.phone ?? '')) {
      _chosen = null;
    }
    changed();
  }

  void clearCustomer() {
    _chosen = null;
    customerName.clear();
    customerPhone.clear();
  }

  /// Those whose name or number holds what was typed.
  Iterable<CustomerDebt> get suggested {
    final text = customerName.text.trim();
    if (_chosen != null || text.isEmpty) return const [];
    return customers.where((c) => holds(c, text)).take(4);
  }

  static bool holds(CustomerDebt c, String text) =>
      c.name.contains(text) || (c.phone ?? '').contains(text);
}
