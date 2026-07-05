import 'package:event_pass/modules/ticket/model/ticket_model.dart';
import 'package:event_pass/shared/networks/network_failure.dart'; // Sesuaikan import

sealed class TicketState {
  const TicketState();
}

class TicketInitial extends TicketState {
  const TicketInitial();
}

class TicketLoading extends TicketState {
  const TicketLoading();
}

class TicketLoaded extends TicketState {
  const TicketLoaded(this.tickets);
  final List<TicketModel> tickets;
}

class TicketError extends TicketState {
  const TicketError(this.failure);
  final NetworkFailure failure;
}
