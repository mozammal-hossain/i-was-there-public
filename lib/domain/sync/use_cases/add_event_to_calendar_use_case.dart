import 'package:googleapis/calendar/v3.dart' as calendar;
import 'package:injectable/injectable.dart';

import '../../../core/data/google_calendar/google_calendar_service.dart';

@injectable
class AddEventToCalendarUseCase {
  AddEventToCalendarUseCase(this._googleCalendarService);

  final GoogleCalendarService _googleCalendarService;

  /// Adds an event to the user's Google Calendar.
  ///
  /// Parameters:
  /// - [title]: Event title/summary
  /// - [description]: Event description
  /// - [start]: Event start time
  /// - [end]: Event end time
  /// - [location]: Event location (optional)
  /// - [attendeeEmails]: List of attendee email addresses (optional)
  /// - [shouldNotifyAttendees]: Whether to send notifications to attendees (default: true)
  ///
  /// Throws an exception if:
  /// - The user is not signed in
  /// - The API request fails
  /// - The [end] time is before the [start] time
  ///
  /// Returns the created [calendar.Event] on success.
  Future<calendar.Event?> call({
    required String title,
    required String description,
    required DateTime start,
    required DateTime end,
    String? location,
    List<String>? attendeeEmails,
    bool shouldNotifyAttendees = true,
  }) async {
    return _googleCalendarService.addEventToCalendar(
      title: title,
      description: description,
      start: start,
      end: end,
      location: location,
      attendeeEmails: attendeeEmails,
      shouldNotifyAttendees: shouldNotifyAttendees,
    );
  }
}
