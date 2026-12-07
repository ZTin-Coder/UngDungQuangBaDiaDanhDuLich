import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viet_du_ky/database/database_helper.dart';
import 'package:viet_du_ky/models/user_model.dart';
import 'package:viet_du_ky/utils/app_constants.dart';

class AuthResult {
  final bool success;
  final String message;
  final UserModel? user;

  const AuthResult({
    required this.success,
    required this.message,
    this.user,
  });
}

class AuthService {
  static final AuthService instance = AuthService._internal();
  AuthService._internal();

  // Danh sách mã băm SHA-256 của các Admin Key hợp lệ được cấp bởi HQ
  // (Tương ứng với mã cấu hình nội bộ: VDK-ADM-2026, VDK-ADM-8888, VDK-ADM-0001)
  static final Set<String> _validAdminKeyHashes = {
    sha256.convert(utf8.encode('vdk_hq_key_VDK-ADM-2026')).toString(),
    sha256.convert(utf8.encode('vdk_hq_key_VDK-ADM-8888')).toString(),
    sha256.convert(utf8.encode('vdk_hq_key_VDK-ADM-0001')).toString(),
  };

  bool verifyAdminKey(String rawAdminKey) {
    final normalized = rawAdminKey.trim().toUpperCase();
    if (normalized.isEmpty) return false;
    final digest =
        sha256.convert(utf8.encode('vdk_hq_key_$normalized')).toString();
    return _validAdminKeyHashes.contains(digest);
  }

  Future<AuthResult> login({
    required String identifier,
    required String password,
    required bool isAdminPortal,
    required bool rememberMe,
  }) async {
    final cleanId = identifier.trim();
    if (cleanId.isEmpty || password.isEmpty) {
      return const AuthResult(
        success: false,
        message: 'Vui lòng nhập đầy đủ định danh tài khoản và mật khẩu.',
      );
    }

    final user = await DatabaseHelper.instance.getUserByIdentifier(cleanId);
    if (user == null) {
      return const AuthResult(
        success: false,
        message: 'Không tìm thấy tài khoản khớp với thông tin đã nhập.',
      );
    }

    if (!user.isActive) {
      return const AuthResult(
        success: false,
        message:
            'Tài khoản này hiện đang bị khóa. Vui lòng liên hệ tổng đài 1900 6868.',
      );
    }

    final inputHash = DatabaseHelper.hashPassword(password);
    // Hỗ trợ cả mật khẩu băm SHA-256 chuẩn và dữ liệu mẫu 'hash_123' từ file SQL gốc
    final isPasswordMatch = user.passwordHash == inputHash ||
        (user.passwordHash == 'hash_123' && password == '12345678');

    if (!isPasswordMatch) {
      return const AuthResult(
        success: false,
        message: 'Mật khẩu truy cập không chính xác. Vui lòng kiểm tra lại.',
      );
    }

    // Kiểm tra phân quyền chặt chẽ: Không cho phép tự nâng quyền bằng cách chọn tab Admin
    if (isAdminPortal && !user.isAdmin) {
      return const AuthResult(
        success: false,
        message:
            'Tài khoản của bạn là Lữ Khách, không có quyền truy cập Cổng Quản Trị Hệ Thống.',
      );
    }

    final prefs = await SharedPreferences.getInstance();
    if (rememberMe && user.userId != null) {
      await prefs.setInt(AppConstants.prefLoggedUserId, user.userId!);
      await prefs.setBool(AppConstants.prefRememberMe, true);
    } else {
      await prefs.remove(AppConstants.prefLoggedUserId);
      await prefs.setBool(AppConstants.prefRememberMe, false);
    }

    return AuthResult(
      success: true,
      message: 'Đăng nhập thành công!',
      user: user,
    );
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    required bool isAdminRole,
    String? adminKey,
  }) async {
    if (fullName.trim().isEmpty ||
        email.trim().isEmpty ||
        phone.trim().isEmpty ||
        password.isEmpty) {
      return const AuthResult(
        success: false,
        message:
            'Vui lòng điền đầy đủ tất cả các trường thông tin bắt buộc (*).',
      );
    }

    if (password.length < 8) {
      return const AuthResult(
        success: false,
        message: 'Mật khẩu phải có tối thiểu 8 ký tự.',
      );
    }

    if (password != confirmPassword) {
      return const AuthResult(
        success: false,
        message: 'Mật khẩu và xác nhận mật khẩu không trùng khớp.',
      );
    }

    if (isAdminRole) {
      if (adminKey == null || adminKey.trim().isEmpty) {
        return const AuthResult(
          success: false,
          message: 'Vui lòng nhập Mã số định danh quản trị (Admin Key).',
        );
      }
      if (!verifyAdminKey(adminKey)) {
        return const AuthResult(
          success: false,
          message:
              'Mã Quản Trị (Admin Key) không hợp lệ. Vui lòng kiểm tra lại mã do HQ cấp.',
        );
      }
    }

    final exists = await DatabaseHelper.instance.isEmailOrPhoneExists(
      email.trim(),
      phone.trim().replaceAll(' ', ''),
    );
    if (exists) {
      return const AuthResult(
        success: false,
        message: 'Email hoặc Số điện thoại này đã được đăng ký trên hệ thống.',
      );
    }

    final now = DateTime.now().toIso8601String();
    final newUser = UserModel(
      email: email.trim(),
      passwordHash: DatabaseHelper.hashPassword(password),
      fullName: fullName.trim(),
      phone: phone.trim().replaceAll(' ', ''),
      avatarPath: isAdminRole
          ? AppConstants.adminAvatarUrl
          : AppConstants.profileMainAvatarUrl,
      role: isAdminRole ? 'ADMIN' : 'TRAVELER',
      status: 'ACTIVE',
      createdAt: now,
      updatedAt: now,
      userCode: isAdminRole
          ? '#ADM-${DateTime.now().millisecondsSinceEpoch % 1000}'
          : '#VDK-${DateTime.now().millisecondsSinceEpoch % 1000}',
      title: isAdminRole
          ? 'Điều phối viên & Quản trị di sản'
          : 'Hội viên Lữ Hành • Ký Sự Ngọc Bích',
      memberTier: isAdminRole ? 'TINH HOA' : 'ĐỒNG',
      rewardPoints: isAdminRole ? 1000 : 200,
      walletBalance: 1500000,
      subRole: isAdminRole ? 'TOUR_MANAGER' : 'TRAVELER',
    );

    final id = await DatabaseHelper.instance.insertUser(newUser);
    return AuthResult(
      success: true,
      message: isAdminRole
          ? 'Xác thực mã thành công! Đã khởi tạo tài khoản Quản Trị / Đối Tác.'
          : 'Chào mừng bạn đến với Việt Du Ký! Tài khoản Lữ Khách đã sẵn sàng.',
      user: newUser.copyWith(userId: id),
    );
  }

  Future<UserModel?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final remember = prefs.getBool(AppConstants.prefRememberMe) ?? false;
    if (!remember) return null;
    final userId = prefs.getInt(AppConstants.prefLoggedUserId);
    if (userId == null) return null;
    return DatabaseHelper.instance.getUserById(userId);
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefLoggedUserId);
  }
}
