import 'package:sisa_layak_app/features/auth/domain/user_profile.dart';

class AuthException implements Exception {
  const AuthException({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;

  @override
  String toString() => 'AuthException($code): $message';
}

abstract class AuthRepository {
  AuthSession? get currentSession;

  Future<AuthSession> login({
    required String email,
    required String password,
  });

  Future<AuthSession> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required UserRole role,
  });

  Future<void> logout();
}

class _PreviewAccount {
  const _PreviewAccount({
    required this.profile,
    required this.password,
  });

  final UserProfile profile;
  final String password;
}

/// In-memory preview repository before backend integration.
/// Uses credential-based role resolution matching POST /auth/login and
/// POST /auth/register in docs/REST-API.md.
class DummyAuthRepository implements AuthRepository {
  DummyAuthRepository._();

  static final DummyAuthRepository instance = DummyAuthRepository._();

  static const String previewBuyerEmail = 'pembeli@sisalayak.id';
  static const String previewBuyerPassword = 'pembeli123';
  static const String previewMerchantEmail = 'penjual@sisalayak.id';
  static const String previewMerchantPassword = 'penjual123';

  final Map<String, _PreviewAccount> _accounts = {
    previewBuyerEmail: const _PreviewAccount(
      profile: UserProfile(
        id: 'u1a2b3c4-0000-0000-0000-000000000001',
        fullName: 'Budi Santoso',
        email: previewBuyerEmail,
        phone: '081234567890',
        role: UserRole.buyer,
      ),
      password: previewBuyerPassword,
    ),
    previewMerchantEmail: const _PreviewAccount(
      profile: UserProfile(
        id: 'u1a2b3c4-0000-0000-0000-000000000002',
        fullName: 'Siti Aminah (Toko Roti Hangat)',
        email: previewMerchantEmail,
        phone: '081298765432',
        role: UserRole.merchant,
      ),
      password: previewMerchantPassword,
    ),
  };

  AuthSession? _currentSession;

  @override
  AuthSession? get currentSession => _currentSession;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final normalizedEmail = email.trim().toLowerCase();
    final account = _accounts[normalizedEmail];

    // Uniform error message to prevent account or role enumeration.
    if (account == null || account.password != password) {
      throw const AuthException(
        code: 'UNAUTHORIZED',
        message: 'Email atau kata sandi salah.',
      );
    }

    final session = AuthSession(
      user: account.profile,
      accessToken: 'preview-jwt-${account.profile.id}',
    );
    _currentSession = session;
    return session;
  }

  @override
  Future<AuthSession> register({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required UserRole role,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final normalizedEmail = email.trim().toLowerCase();
    if (_accounts.containsKey(normalizedEmail)) {
      throw const AuthException(
        code: 'CONFLICT',
        message: 'Email sudah terdaftar. Silakan masuk dengan akun Anda.',
      );
    }

    final id = 'preview-user-${_accounts.length + 1}';
    final profile = UserProfile(
      id: id,
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: phone.trim().isEmpty ? null : phone.trim(),
      role: role,
    );

    _accounts[normalizedEmail] = _PreviewAccount(
      profile: profile,
      password: password,
    );

    final session = AuthSession(
      user: profile,
      accessToken: 'preview-jwt-$id',
    );
    _currentSession = session;
    return session;
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    _currentSession = null;
  }

  /// Resets in-memory state for deterministic widget tests.
  void resetForTesting() {
    _currentSession = null;
    _accounts.removeWhere(
      (key, _) => key != previewBuyerEmail && key != previewMerchantEmail,
    );
  }
}
