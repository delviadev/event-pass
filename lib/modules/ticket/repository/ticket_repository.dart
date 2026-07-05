import 'package:event_pass/modules/ticket/model/ticket_model.dart';
import 'package:event_pass/shared/networks/firestore_paths.dart';
import 'package:event_pass/shared/services/firestore_service.dart';

class TicketRepository {
  TicketRepository({FirestoreService? service})
    : _service = service ?? FirestoreService();

  final FirestoreService _service;

  Stream<List<TicketModel>> getTickets({required String userId}) {
    return _service
        .streamCollection(FirestorePaths.tickets)
        .map(
          (docs) =>
              docs
                  .map((data) {
                    final ticket = TicketModel.fromJson(data);
                    ticket.id = data['_docId'];
                    return ticket;
                  })
                  .where((ticket) => ticket.userId == userId)
                  .toList(),
        );
  }

  Future<TicketModel?> getTicketById(String ticketId) async {
    final data = await _service.getDocument(FirestorePaths.tickets, ticketId);

    if (data == null) return null;

    final ticket = TicketModel.fromJson(data);
    ticket.id = data['_docId'] ?? ticketId;

    return ticket;
  }
}
