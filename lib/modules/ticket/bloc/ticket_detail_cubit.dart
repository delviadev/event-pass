import 'package:event_pass/modules/ticket/bloc/ticket_detail_state.dart';
import 'package:event_pass/modules/ticket/repository/ticket_repository.dart';
import 'package:event_pass/shared/networks/network_failure.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TicketDetailCubit extends Cubit<TicketDetailState> {
  TicketDetailCubit(this._repository) : super(const TicketDetailInitial());

  final TicketRepository _repository;

  Future<void> fetchTicketDetail(String ticketId) async {
    emit(const TicketDetailLoading());
    try {
      final event = await _repository.getTicketById(ticketId);
      if (event != null) {
        emit(TicketDetailLoaded(event));
      } else {
        emit(TicketDetailError(NetworkFailure('Ticket tidak ditemukan')));
      }
    } catch (e) {
      if (e is NetworkFailure) {
        emit(TicketDetailError(e));
      } else {
        emit(TicketDetailError(NetworkFailure(e.toString())));
      }
    }
  }
}
