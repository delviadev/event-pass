import 'package:event_pass/modules/event/model/event_model.dart';
import 'package:event_pass/shared/networks/firestore_paths.dart';
import 'package:event_pass/shared/services/firestore_service.dart';

class EventRepository {
  EventRepository({FirestoreService? service})
    : _service = service ?? FirestoreService();

  final FirestoreService _service;

  Stream<List<EventModel>> getEvents() {
    return _service
        .streamCollection(FirestorePaths.events)
        .map(
          (docs) =>
              docs.map((data) {
                final event = EventModel.fromJson(data);
                event.id = data['_docId'];
                return event;
              }).toList(),
        );
  }

  Future<EventModel?> getEventById(String eventId) async {
    final data = await _service.getDocument(FirestorePaths.events, eventId);
    if (data == null) return null;
    final event = EventModel.fromJson(data);
    event.id = data['_docId'] ?? eventId;
    return event;
  }
}
