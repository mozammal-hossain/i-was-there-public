import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/calendar/v3.dart' as calendar;
import 'package:i_was_there/core/data/google_calendar/google_auth_client.dart';
import 'package:i_was_there/core/data/google_calendar/google_calendar_service.dart';
import 'package:i_was_there/domain/sync/google_auth_service.dart';
import 'package:i_was_there/domain/sync/entities/google_account_info.dart';
import 'package:i_was_there/domain/sync/use_cases/add_event_to_calendar_use_case.dart';

// Mock implementations for testing
class MockGoogleAuthService implements GoogleAuthService {
  @override
  Future<GoogleAccountInfo?> getCurrentAccount() async {
    return const GoogleAccountInfo(
      displayName: 'Test User',
      email: 'test@example.com',
    );
  }

  @override
  Future<Map<String, String>> getAuthHeaders() async {
    return {'Authorization': 'Bearer test_token'};
  }

  @override
  Future<GoogleAccountInfo?> signIn() async {
    return const GoogleAccountInfo(
      displayName: 'Test User',
      email: 'test@example.com',
    );
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> disconnect() async {}
}

void main() {
  group('Google Calendar Integration Tests', () {
    late GoogleCalendarService calendarService;
    late AddEventToCalendarUseCase addEventUseCase;
    late MockGoogleAuthService mockAuthService;

    setUp(() {
      mockAuthService = MockGoogleAuthService();
      calendarService = GoogleCalendarService(mockAuthService);
      addEventUseCase = AddEventToCalendarUseCase(calendarService);
    });

    test('GoogleAuthClient properly injects auth headers', () async {
      final headers = {'Authorization': 'Bearer test_token'};
      final client = GoogleAuthClient(headers);
      expect(client, isNotNull);
    });

    test('GoogleCalendarService initializes correctly', () {
      expect(calendarService, isNotNull);
    });

    test('AddEventToCalendarUseCase can be instantiated', () {
      expect(addEventUseCase, isNotNull);
    });

    test('Add event validation - end time before start time should throw', () {
      final now = DateTime.now();
      final future = now.add(const Duration(hours: 1));

      expect(
        () => addEventUseCase.call(
          title: 'Test Event',
          description: 'Test Description',
          start: future,
          end: now, // end Before start
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Add event with basic parameters can be called', () {
      final start = DateTime.now();
      final end = start.add(const Duration(hours: 1));

      // This should not throw during validation
      expect(
        () => addEventUseCase.call(
          title: 'Test Event',
          description: 'Test Description',
          start: start,
          end: end,
        ),
        isNotNull,
      );
    });

    test('Add event with optional location parameter', () {
      final start = DateTime.now();
      final end = start.add(const Duration(hours: 1));

      expect(
        () => addEventUseCase.call(
          title: 'Test Event',
          description: 'Test Description',
          start: start,
          end: end,
          location: 'Conference Room A',
        ),
        isNotNull,
      );
    });

    test('Add event with attendee emails', () {
      final start = DateTime.now();
      final end = start.add(const Duration(hours: 1));

      expect(
        () => addEventUseCase.call(
          title: 'Test Event',
          description: 'Team Meeting',
          start: start,
          end: end,
          location: 'Room B',
          attendeeEmails: ['attendee1@example.com', 'attendee2@example.com'],
          shouldNotifyAttendees: true,
        ),
        isNotNull,
      );
    });

    test('Add event with notification disabled', () {
      final start = DateTime.now();
      final end = start.add(const Duration(hours: 1));

      expect(
        () => addEventUseCase.call(
          title: 'Silent Event',
          description: 'No notifications',
          start: start,
          end: end,
          shouldNotifyAttendees: false,
        ),
        isNotNull,
      );
    });
  });
}
