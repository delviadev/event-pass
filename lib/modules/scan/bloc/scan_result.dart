import 'package:event_pass/modules/ticket/model/ticket_model.dart';
import 'package:event_pass/shared/networks/network_failure.dart';

sealed class TicketScanResult {
  const TicketScanResult();
}

class TicketScanValid extends TicketScanResult {
  const TicketScanValid(this.ticket);
  final TicketModel ticket;
}

class TicketScanAlreadyUsed extends TicketScanResult {
  const TicketScanAlreadyUsed(this.ticket);
  final TicketModel ticket;
}

class TicketScanCancelled extends TicketScanResult {
  const TicketScanCancelled(this.ticket);
  final TicketModel ticket;
}

class TicketScanNotFound extends TicketScanResult {
  const TicketScanNotFound();
}

class TicketScanError extends TicketScanResult {
  const TicketScanError(this.failure);
  final NetworkFailure failure;
}
