import 'package:event_pass/modules/ticket/model/ticket_model.dart';
import 'package:event_pass/shared/networks/firestore_paths.dart';
import 'package:event_pass/shared/services/firestore_service.dart';

class AdminReportRepository {
  AdminReportRepository({FirestoreService? service})
    : _service = service ?? FirestoreService();

  final FirestoreService _service;

  Stream<List<TicketModel>> getAllTickets() {
    return _service
        .streamCollection(FirestorePaths.tickets)
        .map(
          (docs) =>
              docs.map((data) {
                final ticket = TicketModel.fromJson(data);
                ticket.id = data['_docId'];
                return ticket;
              }).toList(),
        );
  }
}
