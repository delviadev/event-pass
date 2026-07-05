import 'package:event_pass/modules/checkout/repository/checkout_repository.dart';
import 'package:event_pass/modules/event/model/event_model.dart';
import 'package:event_pass/shared/networks/network_failure.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit(this._repository) : super(const CheckoutInitial());

  final CheckoutRepository _repository;

  Future<void> purchaseTicket({
    required EventModel event,
    required String userId,
    required int quantity,
    required double totalPrice,
  }) async {
    emit(const CheckoutLoading());
    try {
      final ticket = await _repository.purchaseTicket(
        event: event,
        userId: userId,
        quantity: quantity,
        totalPrice: totalPrice,
      );
      emit(CheckoutSuccess(ticket));
    } catch (e) {
      if (e is NetworkFailure) {
        emit(CheckoutError(e));
      } else {
        emit(CheckoutError(NetworkFailure(e.toString())));
      }
    }
  }
}
