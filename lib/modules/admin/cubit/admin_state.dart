import 'package:event_pass/modules/ticket/model/ticket_model.dart';
import 'package:event_pass/shared/networks/network_failure.dart';

sealed class AdminState {
  const AdminState();
}

class AdminInitial extends AdminState {
  const AdminInitial();
}

class AdminLoading extends AdminState {
  const AdminLoading();
}

class AdminLoaded extends AdminState {
  const AdminLoaded(this.tickets);

  final List<TicketModel> tickets;

  double get totalRevenue =>
      tickets.fold(0.0, (sum, t) => sum + (t.totalPrice ?? 0));

  int get ticketsSold => tickets.fold(0, (sum, t) => sum + (t.quantity ?? 0));

  double get avgPrice => ticketsSold == 0 ? 0 : totalRevenue / ticketsSold;

  int get uniqueEventCount =>
      tickets.map((t) => t.eventId).whereType<String>().toSet().length;

  List<TicketModel> get sortedByNewest {
    final sorted = [...tickets];
    sorted.sort((a, b) {
      final aDate = a.purchaseDate ?? DateTime(0);
      final bDate = b.purchaseDate ?? DateTime(0);
      return bDate.compareTo(aDate);
    });
    return sorted;
  }
}

class AdminError extends AdminState {
  const AdminError(this.failure);

  final NetworkFailure failure;
}
