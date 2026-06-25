# Event Management System (EMS) — Flutter + Firebase
## Claude Code Implementation Prompt

---

## Project Summary

Build a cross-platform Flutter mobile application for **HELP Events**, an auditorium event management firm. The app serves three user roles: **Auditorium Admin**, **Event Organizer**, and **Attendee**. Backend is **Firebase** (Auth, Firestore, Storage, Cloud Messaging). State management is **Cubit (flutter_bloc)**.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (latest stable) |
| State Management | flutter_bloc (Cubit only) |
| Backend | Firebase (Auth, Firestore, Storage, FCM) |
| Navigation | go_router |
| QR Code Generation | qr_flutter |
| QR Code Scanning | mobile_scanner |
| Charts | fl_chart |
| PDF Export | pdf + printing |
| Image Picker | image_picker |
| Notifications | firebase_messaging + flutter_local_notifications |
| Forms | reactive_forms |
| UI Utilities | cached_network_image, shimmer |

---

## Firebase Collections Schema

```
users/
  {uid}/
    name: string
    email: string
    phone: string
    role: "admin" | "organizer" | "attendee"
    organizationName: string (organizer only)
    createdAt: timestamp

events/
  {eventId}/
    title: string
    description: string
    date: timestamp
    time: string
    organizerId: string
    posterUrl: string (optional)
    status: "active" | "cancelled" | "completed"
    createdAt: timestamp

ticketTypes/
  {ticketTypeId}/
    eventId: string
    category: "general" | "vip" | "senior" | "child"
    price: double
    totalSeats: int
    availableSeats: int
    section: "balcony" | "lower_foyer"
    promoCode: string (optional)
    discountPercent: int (optional)
    promoExpiry: timestamp (optional)

bookings/
  {bookingId}/
    eventId: string
    attendeeId: string
    ticketTypeId: string
    seats: [string]  // e.g. ["A1", "A2"]
    quantity: int
    totalAmount: double
    discountApplied: double
    status: "confirmed" | "cancelled" | "checked_in"
    qrCodeData: string
    bookedAt: timestamp

waitlist/
  {waitlistId}/
    eventId: string
    attendeeId: string
    email: string
    phone: string
    joinedAt: timestamp
    status: "waiting" | "notified" | "converted"

payments/
  {paymentId}/
    bookingId: string
    amount: double
    method: "credit_card" | "ewallet" | "online_banking"
    status: "pending" | "success" | "failed"
    paidAt: timestamp
```

---

## Project Structure

```
lib/
├── main.dart
├── firebase_options.dart
│
├── app/
│   ├── app.dart                   # MaterialApp + go_router setup
│   └── router.dart                # All named routes + role-based guards
│
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   └── app_strings.dart
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── event_model.dart
│   │   ├── ticket_type_model.dart
│   │   ├── booking_model.dart
│   │   ├── waitlist_model.dart
│   │   └── payment_model.dart
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── firestore_service.dart
│   │   ├── storage_service.dart
│   │   └── notification_service.dart
│   └── utils/
│       ├── validators.dart
│       └── date_formatter.dart
│
├── shared/                        # REUSABLE COMPONENTS
│   ├── widgets/
│   │   ├── app_button.dart            # Primary / secondary / outlined variants
│   │   ├── app_text_field.dart        # Consistent input with validation display
│   │   ├── app_card.dart              # Elevated card with padding/radius
│   │   ├── app_loader.dart            # Full-screen and inline loading indicators
│   │   ├── app_snackbar.dart          # Success / error / info snackbars
│   │   ├── app_dialog.dart            # Confirm / alert dialogs
│   │   ├── app_empty_state.dart       # Empty list illustration + message
│   │   ├── app_avatar.dart            # User avatar with fallback initials
│   │   ├── event_card.dart            # Event summary card (used across screens)
│   │   ├── ticket_type_chip.dart      # Colored chip for General/VIP/etc
│   │   ├── section_header.dart        # Section title with optional action button
│   │   └── status_badge.dart         # Booking/event status pill
│   └── cubits/
│       └── auth_cubit/
│           ├── auth_cubit.dart
│           └── auth_state.dart
│
├── features/
│   ├── auth/
│   │   ├── screens/
│   │   │   ├── login_screen.dart
│   │   │   └── change_password_screen.dart
│   │   └── cubit/
│   │       ├── login_cubit.dart
│   │       └── login_state.dart
│   │
│   ├── admin/
│   │   ├── screens/
│   │   │   ├── admin_dashboard_screen.dart
│   │   │   └── register_organizer_screen.dart
│   │   └── cubit/
│   │       ├── admin_cubit.dart
│   │       └── admin_state.dart
│   │
│   ├── events/
│   │   ├── screens/
│   │   │   ├── event_list_screen.dart
│   │   │   ├── event_detail_screen.dart
│   │   │   ├── create_event_screen.dart
│   │   │   └── ticket_setup_screen.dart
│   │   └── cubit/
│   │       ├── event_cubit.dart
│   │       └── event_state.dart
│   │
│   ├── booking/
│   │   ├── screens/
│   │   │   ├── browse_events_screen.dart
│   │   │   ├── seat_picker_screen.dart
│   │   │   ├── booking_summary_screen.dart
│   │   │   └── my_bookings_screen.dart
│   │   └── cubit/
│   │       ├── booking_cubit.dart
│   │       └── booking_state.dart
│   │
│   ├── payment/
│   │   ├── screens/
│   │   │   ├── payment_screen.dart
│   │   │   └── payment_success_screen.dart
│   │   └── cubit/
│   │       ├── payment_cubit.dart
│   │       └── payment_state.dart
│   │
│   ├── checkin/
│   │   ├── screens/
│   │   │   ├── qr_display_screen.dart
│   │   │   └── qr_scanner_screen.dart
│   │   └── cubit/
│   │       ├── checkin_cubit.dart
│   │       └── checkin_state.dart
│   │
│   ├── waitlist/
│   │   ├── screens/
│   │   │   └── waitlist_screen.dart
│   │   └── cubit/
│   │       ├── waitlist_cubit.dart
│   │       └── waitlist_state.dart
│   │
│   └── analytics/
│       ├── screens/
│       │   └── analytics_screen.dart
│       └── cubit/
│           ├── analytics_cubit.dart
│           └── analytics_state.dart
```

---

## Reusable Components — Specifications

### `AppButton`
```dart
// Variants: primary, secondary, outlined, danger
// Props: label, onPressed, isLoading, width, icon
AppButton(
  label: 'Confirm Booking',
  onPressed: () {},
  isLoading: state.isLoading,
  variant: ButtonVariant.primary,
)
```

### `AppTextField`
```dart
// Props: label, hint, controller, validator, obscureText, prefixIcon, suffixIcon, keyboardType
AppTextField(
  label: 'Email',
  hint: 'Enter your email',
  controller: _emailController,
  validator: Validators.email,
  prefixIcon: Icons.email_outlined,
)
```

### `AppCard`
```dart
// Props: child, padding, onTap, elevation, borderRadius
AppCard(
  onTap: () {},
  child: Column(...),
)
```

### `AppLoader`
```dart
// Full screen overlay with semi-transparent backdrop
// Also inline CircularProgressIndicator variant
AppLoader()                    // full screen
AppLoader.inline()             // small inline
```

### `AppSnackbar`
```dart
// Static helper — call from anywhere after context
AppSnackbar.success(context, 'Booking confirmed!');
AppSnackbar.error(context, 'Payment failed. Try again.');
AppSnackbar.info(context, 'You are on the waitlist.');
```

### `AppDialog`
```dart
AppDialog.confirm(
  context,
  title: 'Cancel Booking?',
  message: 'This action cannot be undone.',
  onConfirm: () => cubit.cancelBooking(id),
);
```

### `EventCard`
```dart
// Used in browse, organizer dashboard, admin view
EventCard(
  event: event,
  onTap: () {},
  showOrganizerActions: false,  // shows edit/delete if true
)
```

### `StatusBadge`
```dart
// Color-coded pill: confirmed (green), cancelled (red), waiting (orange), checked_in (blue)
StatusBadge(status: booking.status)
```

---

## Cubit Pattern — Standard Template

Every feature follows this exact pattern:

```dart
// STATE
abstract class FeatureState {}
class FeatureInitial extends FeatureState {}
class FeatureLoading extends FeatureState {}
class FeatureLoaded extends FeatureState {
  final SomeData data;
  FeatureLoaded(this.data);
}
class FeatureError extends FeatureState {
  final String message;
  FeatureError(this.message);
}

// CUBIT
class FeatureCubit extends Cubit<FeatureState> {
  final FirestoreService _firestoreService;
  FeatureCubit(this._firestoreService) : super(FeatureInitial());

  Future<void> loadData() async {
    emit(FeatureLoading());
    try {
      final data = await _firestoreService.getData();
      emit(FeatureLoaded(data));
    } catch (e) {
      emit(FeatureError(e.toString()));
    }
  }
}
```

---

## Feature Implementation Details

---

### Feature 1: Authentication

**Screens:** `LoginScreen`, `ChangePasswordScreen`

**Login Flow:**
- Email + password login via `FirebaseAuth`
- On success, read `users/{uid}` to determine role
- Route to correct dashboard based on role: admin → `/admin`, organizer → `/organizer`, attendee → `/home`
- If `isFirstLogin == true` (stored in Firestore), redirect to `ChangePasswordScreen` before dashboard

**AuthCubit states:** `AuthInitial`, `AuthLoading`, `AuthAuthenticated(UserModel)`, `AuthUnauthenticated`, `AuthError(message)`

**Auth persistence:** Wrap `app.dart` in `StreamBuilder` on `FirebaseAuth.instance.authStateChanges()` — auto-redirect on app start.

---

### Feature 2: Admin — Register Organizer

**Screen:** `RegisterOrganizerScreen`

**Flow:**
1. Admin fills form: Full Name, Email, Phone, Organization Name
2. `AdminCubit.registerOrganizer()` calls Firebase Auth `createUserWithEmailAndPassword` with a default password (`HelpEvents@2025`)
3. Saves user doc to Firestore `users/` with `role: "organizer"`, `isFirstLogin: true`
4. Sends welcome email via Firebase Extension (Trigger Email) or Cloud Function
5. Show success snackbar, clear form

**Validation:** All fields required. Email must be unique (catch `email-already-in-use`).

---

### Feature 3: Event Creation

**Screen:** `CreateEventScreen`

**Fields:** Event Name, Date (DatePicker — disable past dates and already-booked dates), Time (TimePicker), Description, Poster Image (optional, upload to Firebase Storage)

**EventCubit.createEvent():**
1. Validate form
2. Upload poster if provided → get download URL
3. Save to `events/` collection
4. Show confirmation, navigate back to organizer dashboard

**Blocked dates logic:** Query Firestore for existing events, extract dates, pass to `DatePickerDialog` as `selectableDayPredicate`.

---

### Feature 4: Ticket Setup

**Screen:** `TicketSetupScreen`

**UI:** List of ticket type cards. Each card has:
- Category dropdown (General / VIP / Senior Citizen / Child)
- Price field
- Total seats field
- Section assignment (Balcony / Lower Foyer)
- Optional promo code + discount % + expiry date

**Seating Map Widget (reusable `SeatMapWidget`):**
- Visual grid of seats using `CustomPainter` or `GridView`
- Two sections: Balcony (top), Lower Foyer (bottom)
- Color code: available (white/outline), selected (primary color), booked (grey)
- Tapping a seat toggles selection
- Pass `occupiedSeats` list from Firestore to pre-mark booked seats

---

### Feature 5: Ticket Booking & Seat Management

**Screens:** `BrowseEventsScreen` → `EventDetailScreen` → `SeatPickerScreen` → `BookingSummaryScreen`

**BrowseEventsScreen:**
- Stream of active events from Firestore
- `EventCard` list with search/filter bar
- Real-time availability badge on each card

**SeatPickerScreen:**
- Show `SeatMapWidget` with live seat data
- Attendee selects seats; selected seats locked in Firestore using a transaction to prevent double-booking
- Max 10 seats per booking

**BookingSummaryScreen:**
- Show selected seats, ticket type, price breakdown
- Promo code input → `BookingCubit.applyPromoCode()` validates against Firestore
- "Confirm & Pay" → navigate to `PaymentScreen`

**Cancellation:** In `MyBookingsScreen`, show cancel button only if event is > 7 days away. `BookingCubit.cancelBooking()` updates status and releases seats back in Firestore transaction.

---

### Feature 6: Payment

**Screen:** `PaymentScreen`

**UI:**
- Payment method selector: Credit Card, E-Wallet, Online Banking (radio buttons using `TicketTypeChip` style)
- "Pay Now" button with total amount displayed

**PaymentCubit.processPayment():**
1. Create a `payments/` document with status `"pending"`
2. Simulate payment (for now — add real gateway integration later)
3. On success: update payment to `"success"`, update booking to `"confirmed"`, generate QR code data (`bookingId_attendeeId_eventId`), save to booking doc
4. Navigate to `PaymentSuccessScreen` showing QR code via `qr_flutter`
5. Send push notification via FCM

---

### Feature 7: QR Check-In

**QR Display (`QrDisplayScreen`):**
- Show `QrImageView` widget with booking's `qrCodeData`
- Display event name, date, seat numbers below QR

**QR Scanner (`QrScannerScreen`) — Organizer/Admin only:**
- `MobileScannerController` with live camera feed
- On scan: parse `bookingId_attendeeId_eventId`
- `CheckinCubit.validateEntry()` fetches booking from Firestore:
  - If `status == "confirmed"` → update to `"checked_in"`, show green success overlay
  - If `status == "checked_in"` → show "Already checked in" warning
  - If not found → show red error overlay
- Overlay auto-dismisses after 2 seconds for next scan

---

### Feature 8: Waitlist

**Screen:** `WaitlistScreen`

**Flow:**
1. Attendee visits a sold-out event → sees "Join Waitlist" button instead of seat picker
2. `WaitlistCubit.joinWaitlist()` creates a `waitlist/` document
3. When an attendee cancels a booking: Cloud Function (or client trigger) checks waitlist → sends FCM notification to next person in queue
4. Notified attendee has 24 hours to book (implement expiry logic in Cloud Function)
5. Attendee can leave waitlist: `WaitlistCubit.leaveWaitlist()` deletes their doc

---

### Feature 9: Analytics Reports

**Screen:** `AnalyticsScreen`

**Organizer view:**
- Dropdown: select own event
- Period selector: Daily / Weekly / Monthly
- Cards: Total Tickets Sold, Total Revenue, Seat Occupancy %
- `fl_chart` BarChart: tickets sold per day/week/month
- `fl_chart` PieChart: ticket category breakdown (General, VIP, etc.)

**Admin view:**
- Auditorium utilization: events hosted per period, occupancy rates
- Same chart components, different data queries

**PDF Export:**
- "Download PDF" button
- `AnalyticsCubit.exportPdf()` uses `pdf` package to generate a document with charts rendered as images (use `RepaintBoundary` + `toImage()` trick) and summary table
- `Printing.sharePdf()` to share/save

**Firestore queries for analytics:**
```
// Ticket sales for an event
bookings.where('eventId', isEqualTo: id).where('status', isEqualTo: 'confirmed')

// Revenue
sum of booking.totalAmount where eventId matches

// Occupancy
(totalSeats - availableSeats) / totalSeats * 100
```

---

## Navigation / Routing (go_router)

```dart
// Role-based redirect
redirect: (context, state) {
  final authState = context.read<AuthCubit>().state;
  if (authState is AuthUnauthenticated) return '/login';
  if (authState is AuthAuthenticated) {
    switch (authState.user.role) {
      case 'admin': return '/admin';
      case 'organizer': return '/organizer';
      case 'attendee': return '/home';
    }
  }
  return null;
}

// Named routes
/login
/change-password
/admin                          → AdminDashboardScreen
/admin/register-organizer       → RegisterOrganizerScreen
/organizer                      → EventListScreen (organizer's events)
/organizer/events/create        → CreateEventScreen
/organizer/events/:id/tickets   → TicketSetupScreen
/organizer/scanner              → QrScannerScreen
/organizer/analytics            → AnalyticsScreen
/home                           → BrowseEventsScreen (attendee)
/events/:id                     → EventDetailScreen
/events/:id/seats               → SeatPickerScreen
/booking/summary                → BookingSummaryScreen
/booking/payment                → PaymentScreen
/booking/success                → PaymentSuccessScreen
/bookings                       → MyBookingsScreen
/bookings/:id/qr                → QrDisplayScreen
/waitlist/:eventId              → WaitlistScreen
```

---

## pubspec.yaml Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # State Management
  flutter_bloc: ^8.1.5
  equatable: ^2.0.5

  # Firebase
  firebase_core: ^3.3.0
  firebase_auth: ^5.1.4
  cloud_firestore: ^5.2.1
  firebase_storage: ^12.1.3
  firebase_messaging: ^15.0.4

  # Navigation
  go_router: ^14.2.7

  # UI
  cached_network_image: ^3.3.1
  shimmer: ^3.0.0
  fl_chart: ^0.68.0

  # QR
  qr_flutter: ^4.1.0
  mobile_scanner: ^5.1.1

  # PDF
  pdf: ^3.11.1
  printing: ^5.13.1

  # Forms & Utilities
  image_picker: ^1.1.2
  intl: ^0.19.0
  uuid: ^4.4.2
  flutter_local_notifications: ^17.2.2
```

---

## Firebase Security Rules (Firestore)

```js
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function isAdmin() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    function isOrganizer() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'organizer';
    }
    function isOwner(uid) {
      return request.auth.uid == uid;
    }

    match /users/{uid} {
      allow read: if request.auth != null && (isOwner(uid) || isAdmin());
      allow create: if isAdmin();
      allow update: if isOwner(uid) || isAdmin();
    }

    match /events/{eventId} {
      allow read: if request.auth != null;
      allow create, update, delete: if isOrganizer() || isAdmin();
    }

    match /ticketTypes/{id} {
      allow read: if request.auth != null;
      allow write: if isOrganizer() || isAdmin();
    }

    match /bookings/{id} {
      allow read: if request.auth != null && 
        (isOwner(resource.data.attendeeId) || isOrganizer() || isAdmin());
      allow create: if request.auth != null;
      allow update: if isOwner(resource.data.attendeeId) || isOrganizer() || isAdmin();
    }

    match /waitlist/{id} {
      allow read, write: if request.auth != null;
    }

    match /payments/{id} {
      allow read: if isOwner(resource.data.attendeeId) || isAdmin();
      allow create: if request.auth != null;
    }
  }
}
```

---

## Implementation Notes for Claude Code

1. **Start with** `core/models/` and `core/services/` — all features depend on these.
2. **Build shared widgets next** — `AppButton`, `AppTextField`, `AppCard`, `AppLoader`, `AppSnackbar`, `EventCard`. Keep them stateless and prop-driven.
3. **Auth feature first** — login + role routing must work before building any other screen.
4. **Use `BlocBuilder` and `BlocListener` together** (`BlocConsumer`) when a state change needs both UI rebuild AND a side effect (navigation, snackbar).
5. **Firestore streams** — use `snapshots()` for real-time data (seat availability, event lists). Use `get()` for one-time reads (booking confirmation details).
6. **Seat locking** — use `runTransaction()` when booking seats to prevent race conditions.
7. **Keep Cubits thin** — business logic in `core/services/`, Cubits just call services and emit states.
8. **Error handling** — every Cubit method wraps in try/catch and emits `ErrorState` with a user-friendly message. Screens listen and show `AppSnackbar.error()`.
9. **All money values** stored as integers in cents (e.g., RM 25.00 → `2500`) to avoid floating point issues.
10. **Image uploads** — compress before upload using `image_picker` quality parameter (`imageQuality: 70`).

---

## Seed Data (for testing)

Create a script or Firestore import for:
- 1 admin user: `admin@helpevents.com` / `Admin@123`
- 1 organizer: `organizer@helpevents.com` / `HelpEvents@2025` (isFirstLogin: true)
- 2 sample events with ticket types and 50 seats each
- 1 sample booking with QR data

---

*End of prompt. Begin implementation from `main.dart` and work top-down through the structure above.*
