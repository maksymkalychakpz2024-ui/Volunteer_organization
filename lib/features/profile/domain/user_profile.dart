import 'package:volunteer_events_organizer/core/utils/name_utils.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.email,
    required this.photoUrl,
    required this.hasPassword,
    required this.hasGoogle,
  });

  final String id;
  final String displayName;
  final String email;
  final String? photoUrl;

  final bool hasPassword;

  final bool hasGoogle;

  String get firstName => splitDisplayName(displayName).first;
  String get lastName => splitDisplayName(displayName).last;

  String get shownName =>
      displayName.trim().isEmpty ? 'Користувач' : displayName.trim();

  String get initials {
    if (firstName.isNotEmpty) {
      final last = lastName.isNotEmpty ? lastName[0] : '';
      return '${firstName[0]}$last'.toUpperCase();
    }
    return email.isNotEmpty ? email[0].toUpperCase() : '?';
  }
}
