import 'package:event_pass/modules/ticket/model/ticket_model.dart';
import 'package:event_pass/shared/networks/network_failure.dart';

sealed class TicketDetailState {
  const TicketDetailState();
}

class TicketDetailInitial extends TicketDetailState {
  const TicketDetailInitial();
}

class TicketDetailLoading extends TicketDetailState {
  const TicketDetailLoading();
}

class TicketDetailLoaded extends TicketDetailState {
  const TicketDetailLoaded(this.ticket);

  final TicketModel ticket;
}

class TicketDetailError extends TicketDetailState {
  const TicketDetailError(this.failure);

  final NetworkFailure failure;
}
