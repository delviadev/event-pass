import 'package:event_pass/modules/event/model/event_model.dart';
import 'package:event_pass/shared/networks/network_failure.dart';

sealed class EventDetailState {
  const EventDetailState();
}

class EventDetailInitial extends EventDetailState {
  const EventDetailInitial();
}

class EventDetailLoading extends EventDetailState {
  const EventDetailLoading();
}

class EventDetailLoaded extends EventDetailState {
  const EventDetailLoaded(this.event);

  final EventModel event;
}

class EventDetailError extends EventDetailState {
  const EventDetailError(this.failure);

  final NetworkFailure failure;
}
