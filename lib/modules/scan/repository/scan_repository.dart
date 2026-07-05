import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:event_pass/modules/scan/bloc/scan_result.dart';
import 'package:event_pass/modules/ticket/model/ticket_model.dart';
import 'package:event_pass/shared/networks/firestore_paths.dart';
import 'package:event_pass/shared/networks/network_failure.dart';

class ScanRepository {
  ScanRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<TicketScanResult> checkInTicket(
    String qrData, {
    String? scannedBy,
  }) async {
    try {
      final query =
          await _firestore
              .collection(FirestorePaths.tickets)
              .where('qrCodeData', isEqualTo: qrData)
              .limit(1)
              .get();

      if (query.docs.isEmpty) {
        return const TicketScanNotFound();
      }

      final docRef = query.docs.first.reference;

      return await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);

        if (!snapshot.exists) {
          return const TicketScanNotFound();
        }

        final ticket = TicketModel.fromJson(snapshot.data()!)..id = snapshot.id;

        if (ticket.status == 'used') {
          return TicketScanAlreadyUsed(ticket);
        }

        if (ticket.status == 'cancelled') {
          return TicketScanCancelled(ticket);
        }

        transaction.update(docRef, {
          'status': 'used',
          'scannedAt': Timestamp.now(),
          if (scannedBy != null) 'scannedBy': scannedBy,
        });

        ticket.status = 'used';
        return TicketScanValid(ticket);
      });
    } catch (e) {
      return TicketScanError(NetworkFailure.fromException(e));
    }
  }
}
