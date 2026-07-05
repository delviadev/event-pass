import 'package:event_pass/modules/ticket/model/ticket_model.dart';
import 'package:event_pass/shared/networks/network_failure.dart';

sealed class CheckoutState {
  const CheckoutState();
}

class CheckoutInitial extends CheckoutState {
  const CheckoutInitial();
}

class CheckoutLoading extends CheckoutState {
  const CheckoutLoading();
}

class CheckoutSuccess extends CheckoutState {
  const CheckoutSuccess(this.ticket);

  final TicketModel ticket;
}

class CheckoutError extends CheckoutState {
  const CheckoutError(this.failure);

  final NetworkFailure failure;
}
