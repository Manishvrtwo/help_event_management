import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/auth_service.dart';
import 'admin_state.dart';

class AdminCubit extends Cubit<AdminState> {
  final AuthService _authService;

  AdminCubit(this._authService) : super(AdminInitial());

  Future<void> registerOrganizer({
    required String name,
    required String email,
    required String phone,
    required String organizationName,
  }) async {
    emit(AdminLoading());
    try {
      final organizer = await _authService.createOrganizerAccount(
        email: email,
        name: name,
        phone: phone,
        organizationName: organizationName,
      );
      emit(OrganizerRegistered(organizer));
    } on Exception catch (e) {
      final msg = e.toString();
      if (msg.contains('email-already-in-use')) {
        emit(AdminError('This email is already registered.'));
      } else {
        emit(AdminError('Failed to register organizer. Please try again.'));
      }
    }
  }
}
