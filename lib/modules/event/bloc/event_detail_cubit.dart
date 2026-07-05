import 'package:event_pass/modules/event/repository/event_repository.dart';
import 'package:event_pass/shared/networks/network_failure.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'event_detail_state.dart';

class EventDetailCubit extends Cubit<EventDetailState> {
  EventDetailCubit(this._repository) : super(const EventDetailInitial());

  final EventRepository _repository;

  Future<void> fetchEventDetail(String eventId) async {
    emit(const EventDetailLoading());
    try {
      final event = await _repository.getEventById(eventId);
      if (event != null) {
        emit(EventDetailLoaded(event));
      } else {
        emit(EventDetailError(NetworkFailure('Event tidak ditemukan')));
      }
    } catch (e) {
      if (e is NetworkFailure) {
        emit(EventDetailError(e));
      } else {
        emit(EventDetailError(NetworkFailure(e.toString())));
      }
    }
  }
}
