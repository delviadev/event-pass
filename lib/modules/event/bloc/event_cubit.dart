import 'dart:async';

import 'package:event_pass/modules/event/repository/event_repository.dart';
import 'package:event_pass/shared/networks/network_failure.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'event_state.dart';

class EventCubit extends Cubit<EventState> {
  EventCubit({EventRepository? repository})
    : _repository = repository ?? EventRepository(),
      super(const EventInitial());

  final EventRepository _repository;
  StreamSubscription? _eventsSubscription;

  void fetchEvents() {
    emit(const EventLoading());

    _eventsSubscription?.cancel();
    _eventsSubscription = _repository.getEvents().listen(
      (events) {
        emit(EventLoaded(events));
      },
      onError: (error) {
        emit(EventError(NetworkFailure.fromException(error)));
      },
    );
  }

  @override
  Future<void> close() {
    _eventsSubscription?.cancel();
    return super.close();
  }
}
