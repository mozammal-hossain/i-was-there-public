import 'package:googleapis/calendar/v3.dart' as calendar;
import 'package:injectable/injectable.dart';
import '../../../core/logging.dart';
import '../../../domain/sync/google_auth_service.dart';
import 'google_auth_client.dart';

@lazySingleton
class GoogleCalendarService {
  GoogleCalendarService(this._googleAuthService);

  final GoogleAuthService _googleAuthService;
  calendar.CalendarApi? _calendarApi;

  Future<bool> ensureSignedIn() async {
    final account = await _googleAuthService.getCurrentAccount();
    if (account == null) return false;
    return true;
  }

  /// Initializes [_calendarApi] with an authenticated client when the user is
  /// signed in. Idempotent; no-op if already initialized.
  Future<void> _ensureCalendarApi() async {
    if (_calendarApi != null) return;
    final account = await _googleAuthService.getCurrentAccount();
    if (account == null) throw Exception('Not signed in to Google Calendar');
    final headers = await _googleAuthService.getAuthHeaders();
    final client = GoogleAuthClient(headers);
    _calendarApi = calendar.CalendarApi(client);
  }

  Future<List<calendar.Event>> getUpcomingEvents({int maxResults = 10}) async {
    await _ensureCalendarApi();
    final events = await _calendarApi!.events.list(
      "primary",
      maxResults: maxResults,
      orderBy: 'startTime',
      singleEvents: true,
      timeMin: DateTime.now().toUtc(),
    );
    return events.items ?? [];
  }

  /// Adds an event to the user's primary Google Calendar.
  ///
  /// Parameters:
  /// - [title]: Event title/summary (required)
  /// - [description]: Event description (required)
  /// - [start]: Event start time (required)
  /// - [end]: Event end time (required)
  /// - [location]: Event location (optional)
  /// - [attendeeEmails]: List of attendee email addresses (optional)
  /// - [shouldNotifyAttendees]: Whether to send notifications to attendees (default: true)
  ///
  /// Throws an exception if:
  /// - The user is not signed in
  /// - The API request fails
  /// - End time is before start time
  /// - Invalid email addresses in attendeeEmails
  ///
  /// Returns the created [calendar.Event] on success.
  Future<calendar.Event?> addEventToCalendar({
    required String title,
    required String description,
    required DateTime start,
    required DateTime end,
    String? location,
    List<String>? attendeeEmails,
    bool shouldNotifyAttendees = true,
  }) async {
    appLogger.d('Adding event to calendar: $title');

    await _ensureCalendarApi();

    // Ensure end time is after start time
    if (end.isBefore(start)) {
      throw ArgumentError('Event end time must be after start time');
    }

    // Convert email strings to EventAttendee objects
    List<calendar.EventAttendee>? attendees;
    if (attendeeEmails != null && attendeeEmails.isNotEmpty) {
      attendees = attendeeEmails
          .map((email) => calendar.EventAttendee(email: email))
          .toList();
    }

    // Get timezone for event
    final timeZone = _getTimeZone(start);

    // Construct the calendar event
    final event = calendar.Event(
      summary: title,
      description: description,
      location: location,
      attendees: attendees,
      start: calendar.EventDateTime(dateTime: start, timeZone: timeZone),
      end: calendar.EventDateTime(dateTime: end, timeZone: timeZone),
    );

    try {
      final createdEvent = await _calendarApi!.events.insert(
        event,
        'primary',
        sendNotifications: shouldNotifyAttendees,
      );
      appLogger.i('Event added to calendar: ${createdEvent.summary}');
      return createdEvent;
    } catch (e) {
      appLogger.e('Failed to add event to calendar', error: e);
      rethrow;
    }
  }

  /// Gets the IANA timezone name for a DateTime.
  /// Currently returns 'UTC' as a fallback.
  /// In a production app, you could use the 'timezone' package to get
  /// the device's timezone, or derive it from the DateTime's timeZoneName.
  // Returns UTC. To use device timezone add the 'timezone' package and use
  // tz.TZDateTime.now(tz.local).timeZoneName instead.
  String _getTimeZone(DateTime dateTime) => 'UTC';
}
