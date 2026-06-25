import '../../../core/models/event_model.dart';
import '../../../core/models/ticket_type_model.dart';

abstract class EventState {}

class EventInitial extends EventState {}

class EventLoading extends EventState {}

class EventsLoaded extends EventState {
  final List<EventModel> events;
  EventsLoaded(this.events);
}

class EventDetailLoaded extends EventState {
  final EventModel event;
  final List<TicketTypeModel> ticketTypes;
  EventDetailLoaded(this.event, this.ticketTypes);
}

class EventCreated extends EventState {
  final String eventId;
  EventCreated(this.eventId);
}

class EventUpdated extends EventState {}

class EventDeleted extends EventState {}

class TicketTypeSaved extends EventState {}

class EventError extends EventState {
  final String message;
  EventError(this.message);
}
