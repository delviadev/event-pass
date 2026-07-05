import 'package:event_pass/modules/event/model/event_model.dart';
import 'package:event_pass/shared/networks/network_failure.dart';

sealed class EventState {
  const EventState();
}

class EventInitial extends EventState {
  const EventInitial();
}

class EventLoading extends EventState {
  const EventLoading();
}

class EventLoaded extends EventState {
  const EventLoaded(this.events);

  final List<EventModel> events;

  List<EventModel> get upcomingEvents =>
      events.where((e) => e.isUpcoming).toList();

  List<EventModel> get ongoingEvents =>
      events.where((e) => e.isOngoing).toList();
}

class EventError extends EventState {
  const EventError(this.failure);

  final NetworkFailure failure;
}
