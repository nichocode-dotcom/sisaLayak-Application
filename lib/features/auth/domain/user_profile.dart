/// Matches `user_role` enum in docs/SCHEMASQL.md.
enum UserRole {
  buyer('buyer', 'Pembeli'),
  merchant('merchant', 'Penjual UMKM');

  const UserRole(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static UserRole fromApiValue(String value) {
    return UserRole.values.firstWhere(
      (role) => role.apiValue == value,
      orElse: () => UserRole.buyer,
    );
  }
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.phone,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final UserRole role;
}

class AuthSession {
  const AuthSession({
    required this.user,
    required this.accessToken,
  });

  final UserProfile user;
  final String accessToken;
}
