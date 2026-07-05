import 'dart:async';

import 'package:event_pass/modules/ticket/bloc/ticket_state.dart';
import 'package:event_pass/modules/ticket/repository/ticket_repository.dart';
import 'package:event_pass/shared/networks/network_failure.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TicketCubit extends Cubit<TicketState> {
  TicketCubit({required this.userId, TicketRepository? repository})
    : _repository = repository ?? TicketRepository(),
      super(const TicketInitial());

  final String userId;
  final TicketRepository _repository;
  StreamSubscription? _eventsSubscription;

  void fetchTickets() {
    emit(const TicketLoading());

    _eventsSubscription?.cancel();
    _eventsSubscription = _repository
        .getTickets(userId: userId)
        .listen(
          (events) {
            emit(TicketLoaded(events));
          },
          onError: (error) {
            emit(TicketError(NetworkFailure.fromException(error)));
          },
        );
  }

  @override
  Future<void> close() {
    _eventsSubscription?.cancel();
    return super.close();
  }
}
