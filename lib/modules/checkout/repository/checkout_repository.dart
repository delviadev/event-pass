import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:event_pass/modules/event/model/event_model.dart';
import 'package:event_pass/modules/ticket/model/ticket_model.dart';
import 'package:event_pass/shared/networks/firestore_paths.dart';
import 'package:event_pass/shared/networks/network_failure.dart';

class CheckoutRepository {
  CheckoutRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<TicketModel> purchaseTicket({
    required EventModel event,
    required String userId,
    required int quantity,
    required double totalPrice,
    String attendeeName = 'Dummy Attendee',
  }) async {
    final eventRef = _firestore.collection(FirestorePaths.events).doc(event.id);
    final ticketRef = _firestore.collection(FirestorePaths.tickets).doc();

    try {
      return await _firestore.runTransaction<TicketModel>((transaction) async {
        final eventSnapshot = await transaction.get(eventRef);

        if (!eventSnapshot.exists) {
          throw const NetworkFailure('Event ini sudah tidak tersedia.');
        }

        final eventData = eventSnapshot.data()!;
        final quota = (eventData['quota'] as num?)?.toInt() ?? 0;
        final ticketsSold = (eventData['ticketsSold'] as num?)?.toInt() ?? 0;
        final remainingQuota = quota - ticketsSold;

        if (remainingQuota < quantity) {
          throw NetworkFailure(
            remainingQuota <= 0
                ? 'Maaf, tiket untuk event ini sudah habis.'
                : 'Sisa tiket tinggal $remainingQuota, kurangi jumlah tiket kamu.',
          );
        }

        final newTicket = TicketModel(
          id: ticketRef.id,
          eventId: event.id,
          eventName: event.title,
          imageUrl: event.imageUrl,
          location: event.location,
          eventDate: event.startDate,
          userId: userId,
          attendeeName: attendeeName,
          quantity: quantity,
          totalPrice: totalPrice,
          status: 'active',
          qrCodeData: '${ticketRef.id}|${event.id}',
          purchaseDate: DateTime.now(),
        );

        final ticketData = newTicket.toJson();
        ticketData['purchaseDate'] = FieldValue.serverTimestamp();

        transaction.set(ticketRef, ticketData);
        transaction.update(eventRef, {
          'ticketsSold': FieldValue.increment(quantity),
        });

        return newTicket;
      });
    } catch (e) {
      if (e is NetworkFailure) rethrow;
      throw NetworkFailure.fromException(e);
    }
  }
}
