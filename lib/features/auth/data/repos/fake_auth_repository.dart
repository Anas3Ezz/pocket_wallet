import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:pocket_wallet/features/auth/domain/entities/send_code_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/verify_code_result.dart';
import 'package:pocket_wallet/features/auth/domain/repos/auth_repository.dart';
import 'package:pocket_wallet/features/auth/domain/validators/phone_validator.dart';
import 'package:pocket_wallet/features/auth/domain/validators/pin_validator.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._local, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const correctCode = '123456';
  static const networkErrorPhone = '+201000000000';
  static const codeLifetime = Duration(minutes: 2);
  static const maxWrongTries = 5;
  static const maxCodes = 4;
  static const lockDuration = Duration(hours: 2);

  final AuthLocalDataSource _local;
  final DateTime Function() _clock;
  final _sessions = <String, _Session>{};
  String? _verifiedPhone;

  @override
  Future<ApiResult<SendCodeResult>> sendCode(String phone) async {
    final normalized = normalizePhone(phone);
    if (normalized == null) return const ApiFailure(ServerFailure());
    if (normalized == networkErrorPhone) {
      return const ApiFailure(NetworkFailure());
    }

    final session = _sessionFor(normalized);
    if (session.isLockedAt(_clock())) {
      return const ApiSuccess(SendCodeResult.lockedOut);
    }
    if (session.codesSent == maxCodes) {
      _lock(session);
      return const ApiSuccess(SendCodeResult.lockedOut);
    }

    session
      ..codesSent += 1
      ..wrongTries = 0
      ..issuedAt = _clock();
    return const ApiSuccess(SendCodeResult.sent);
  }

  @override
  Future<ApiResult<VerifyCodeResult>> verifyCode({
    required String phone,
    required String code,
  }) async {
    final normalized = normalizePhone(phone);
    final session = _sessions[normalized];
    final issuedAt = session?.issuedAt;
    if (normalized == null || session == null || issuedAt == null) {
      return const ApiFailure(ServerFailure());
    }

    if (session.isLockedAt(_clock()) || session.wrongTries == maxWrongTries) {
      return const ApiSuccess(VerifyCodeResult.tooManyTries);
    }
    if (_clock().difference(issuedAt) > codeLifetime) {
      _lockIfLastCode(session);
      return const ApiSuccess(VerifyCodeResult.expired);
    }
    if (code == correctCode) {
      _sessions.remove(normalized);
      return await _codeAccepted(normalized);
    }

    session.wrongTries += 1;
    if (session.wrongTries < maxWrongTries) {
      return const ApiSuccess(VerifyCodeResult.wrongCode);
    }
    _lockIfLastCode(session);
    return const ApiSuccess(VerifyCodeResult.tooManyTries);
  }

  @override
  Future<ApiResult<void>> savePin(String pin) async {
    final phone = _verifiedPhone;
    if (phone == null || !isStrongPin(pin)) {
      return const ApiFailure(ServerFailure());
    }
    try {
      await _local.savePinFlag(phone);
      await _local.saveSession(phone);
      _verifiedPhone = null;
      return const ApiSuccess(null);
    } on Exception {
      return const ApiFailure(UnknownFailure());
    }
  }

  @override
  Future<ApiResult<bool>> hasSession() async {
    try {
      return ApiSuccess(await _local.hasSession());
    } on Exception {
      return const ApiFailure(UnknownFailure());
    }
  }

  @override
  Future<ApiResult<void>> logout() async {
    _verifiedPhone = null;
    try {
      await _local.clearSession();
      return const ApiSuccess(null);
    } on Exception {
      return const ApiFailure(UnknownFailure());
    }
  }

  Future<ApiResult<VerifyCodeResult>> _codeAccepted(String phone) async {
    _verifiedPhone = null;
    try {
      if (await _local.hasPin(phone)) {
        await _local.saveSession(phone);
        return const ApiSuccess(VerifyCodeResult.authenticated);
      }
      _verifiedPhone = phone;
      return const ApiSuccess(VerifyCodeResult.pinRequired);
    } on Exception {
      return const ApiFailure(UnknownFailure());
    }
  }

  _Session _sessionFor(String phone) {
    final session = _sessions[phone];
    if (session != null && !session.lockEndedAt(_clock())) return session;
    return _sessions[phone] = _Session();
  }

  void _lockIfLastCode(_Session session) {
    if (session.codesSent == maxCodes) _lock(session);
  }

  void _lock(_Session session) {
    session.lockedUntil = _clock().add(lockDuration);
  }
}

class _Session {
  int codesSent = 0;
  int wrongTries = 0;
  DateTime? issuedAt;
  DateTime? lockedUntil;

  bool isLockedAt(DateTime now) {
    final until = lockedUntil;
    return until != null && now.isBefore(until);
  }

  bool lockEndedAt(DateTime now) {
    final until = lockedUntil;
    return until != null && !now.isBefore(until);
  }
}
