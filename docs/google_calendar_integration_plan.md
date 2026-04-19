# Adding Event to Google Calendar

This plan outlines the approach for inserting events into Google Calendar using the existing Google Sign-In setup in your Flutter app.

## Proposed Changes

We will introduce a new service or update the existing `GoogleAuthService` to include the calendar event insertion logic using the `googleapis` calendar v3 API.

### Authentication & Dependencies

Ensure the following dependencies are present in `pubspec.yaml`:
- `google_sign_in: ^7.2.0`
- `googleapis: ^16.0.0`
We will use a custom authenticated HTTP client to minimize adding new dependencies like `extension_google_sign_in_as_googleapis_auth`.

### Google SignIn Scopes

We must request the correct OAuth scopes during Google SignIn to get permission for calendar support. Add the following to your requested scopes when initializing `GoogleSignIn`:

```dart
const List<String> scopes = <String>[
  'email',
  'https://www.googleapis.com/auth/calendar.events', // Required for adding events
];
```

### Implementation Details

#### 1. `google_auth_client.dart`
Create an adapter `GoogleAuthClient` that extends `http.BaseClient`. This client will inject the auth headers provided by `google_sign_in` into every `googleapis` request automatically.

```dart
import 'package:http/http.dart' as http;

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _client.send(request..headers.addAll(_headers));
  }
}
```

#### 2. Event Insertion Logic (`calendar_service.dart` or similar)
Create a method to construct and insert the event into the user's primary calendar.

```dart
import 'package:googleapis/calendar/v3.dart' as calendar;
import 'package:google_sign_in/google_sign_in.dart';

Future<void> addEventToCalendar({
  required GoogleSignInAccount account, 
  required String title, 
  required String description,
  required DateTime start, 
  required DateTime end,
}) async {
  // 1. Get Authentication Headers
  final headers = await account.authHeaders;
  
  // 2. Create Authenticated Client
  final authClient = GoogleAuthClient(headers);
  
  // 3. Initialize Calendar API
  final calendarApi = calendar.CalendarApi(authClient);

  // 4. Construct the Event
  final event = calendar.Event(
    summary: title,
    description: description,
    start: calendar.EventDateTime(
      dateTime: start,
      timeZone: start.timeZoneName,
    ),
    end: calendar.EventDateTime(
      dateTime: end,
      timeZone: end.timeZoneName,
    ),
  );

  // 5. Insert Event
  await calendarApi.events.insert(event, 'primary');
}
```

## Verification Plan

### Manual Verification
1. **Clear App Data or Sign Out:** This forces the Google Sign-In consent screen to appear again so you can accept the new Calendar scopes.
2. Sign in with Google and ensure you check the box that allows the app to manage your calendar.
3. Trigger the `addEventToCalendar` function with a test event from the app.
4. Open your web or mobile Google Calendar and verify the event is created successfully at the specified time.
