import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viet_du_ky/providers/auth_controller.dart';
import 'package:viet_du_ky/services/auth_service.dart';
import 'package:viet_du_ky/utils/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TwoFactorPasswordView extends StatefulWidget {
  const TwoFactorPasswordView({super.key});

  @override
  State<TwoFactorPasswordView> createState() => _TwoFactorPasswordViewState();
}

class _TwoFactorPasswordViewState extends State<TwoFactorPasswordView> {
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _verifyPassword() {
    final authController = AuthController.instance;
    if (!authController.verifyCurrentPassword(_passwordController.text)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              'Mật khẩu hiện tại không chính xác.',
              style: GoogleFonts.beVietnamPro(fontSize: 13),
            ),
          ),
        );
      return;
    }

    final user = authController.currentUser;
    if (user?.userId == null) return;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TwoFactorMethodView(
          userId: user!.userId!,
          phone: user.phone ?? '',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(
          'Xác thực 2 yếu tố',
          style: GoogleFonts.beVietnamPro(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.shield_outlined,
                  size: 30,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Xác nhận danh tính',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Nhập mật khẩu tài khoản hiện tại để tiếp tục thiết lập xác thực 2 yếu tố.',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 13,
                    height: 1.5,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Mật khẩu hiện tại',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      onPressed: () => setState(
                        () => _obscurePassword = !_obscurePassword,
                      ),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onSubmitted: (_) => _verifyPassword(),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _verifyPassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: Text(
                      'Tiếp tục',
                      style: GoogleFonts.beVietnamPro(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TwoFactorMethodView extends StatefulWidget {
  final int userId;
  final String phone;

  const TwoFactorMethodView({
    super.key,
    required this.userId,
    required this.phone,
  });

  static String enabledKey(int userId) => 'two_factor_enabled_$userId';
  static String methodKey(int userId) => 'two_factor_method_$userId';

  @override
  State<TwoFactorMethodView> createState() => _TwoFactorMethodViewState();
}

class _TwoFactorMethodViewState extends State<TwoFactorMethodView> {
  bool _isLoading = true;
  bool _isEnabled = false;
  String? _enabledMethod;

  @override
  void initState() {
    super.initState();
    _loadSavedSetup();
  }

  Future<void> _loadSavedSetup() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _isEnabled =
          prefs.getBool(TwoFactorMethodView.enabledKey(widget.userId)) ?? false;
      _enabledMethod =
          prefs.getString(TwoFactorMethodView.methodKey(widget.userId));
      _isLoading = false;
    });
  }

  Future<void> _enableTwoFactor(String method) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(TwoFactorMethodView.methodKey(widget.userId), method);
    await prefs.setBool(TwoFactorMethodView.enabledKey(widget.userId), true);
    if (!mounted) return;
    setState(() {
      _isEnabled = true;
      _enabledMethod = method;
    });
    _showSuccess(method);
  }

  Future<void> _requestDisable() async {
    final passwordController = TextEditingController();
    String? errorMessage;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            'Tắt xác thực 2 yếu tố',
            style: GoogleFonts.beVietnamPro(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nhập mật khẩu hiện tại để xác nhận tắt tính năng.',
                style: GoogleFonts.beVietnamPro(
                  fontSize: 13,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: passwordController,
                obscureText: true,
                onChanged: (_) => setDialogState(() => errorMessage = null),
                decoration: InputDecoration(
                  labelText: 'Mật khẩu hiện tại',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  errorText: errorMessage,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!AuthController.instance.verifyCurrentPassword(
                  passwordController.text,
                )) {
                  setDialogState(
                    () => errorMessage = 'Mật khẩu hiện tại không chính xác.',
                  );
                  return;
                }
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Xác nhận'),
            ),
          ],
        ),
      ),
    );
    passwordController.dispose();

    if (confirmed != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(TwoFactorMethodView.enabledKey(widget.userId));
    await prefs.remove(TwoFactorMethodView.methodKey(widget.userId));
    if (!mounted) return;
    setState(() {
      _isEnabled = false;
      _enabledMethod = null;
    });
    _showMessage('Đã tắt xác thực 2 yếu tố.');
  }

  Future<void> _configureSms() async {
    final phoneController = TextEditingController(text: widget.phone);
    String? validationMessage;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            'Thiết lập SMS',
            style: GoogleFonts.beVietnamPro(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nhập số điện thoại để mô phỏng nhận mã xác thực.',
                style: GoogleFonts.beVietnamPro(
                  fontSize: 13,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Số điện thoại',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  errorText: validationMessage,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!AuthService.isValidPhone(phoneController.text)) {
                  setDialogState(
                    () => validationMessage =
                        'Nhập số điện thoại gồm 10 chữ số hoặc mã +84.',
                  );
                  return;
                }
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Xác nhận'),
            ),
          ],
        ),
      ),
    );
    phoneController.dispose();
    if (confirmed == true) await _enableTwoFactor('SMS');
  }

  Future<void> _configureAuthenticator() async {
    final confirmed = await _showConfirmation(
      title: 'Ứng dụng xác thực',
      message:
          'Đây là bước mô phỏng. Ứng dụng xác thực bên ngoài chưa được liên kết.',
    );
    if (confirmed) await _enableTwoFactor('Ứng dụng xác thực');
  }

  Future<void> _configureRecoveryCodes() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Mã khôi phục mẫu',
          style: GoogleFonts.beVietnamPro(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        content: Text(
          'VDK-DEMO-4821\nVDK-DEMO-9057\nVDK-DEMO-1634\n\n'
          'Đây chỉ là mã minh họa, không có giá trị khôi phục thật.',
          style: GoogleFonts.beVietnamPro(
            fontSize: 13,
            height: 1.6,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Đóng'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Đã lưu mã'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _enableTwoFactor('Mã khôi phục');
  }

  Future<bool> _showConfirmation({
    required String title,
    required String message,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(title),
            content: Text(
              message,
              style: GoogleFonts.beVietnamPro(
                fontSize: 13,
                height: 1.5,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Hủy'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Xác nhận'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showSuccess(String method) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Thiết lập xác thực 2 yếu tố qua $method thành công (mô phỏng).',
            style: GoogleFonts.beVietnamPro(fontSize: 13),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(
          'Chọn phương thức xác thực',
          style: GoogleFonts.beVietnamPro(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (_isEnabled) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryContainer.withOpacity(0.55),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tính năng xác thực 2 yếu tố đang bật',
                                style: GoogleFonts.beVietnamPro(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                              if (_enabledMethod != null) ...[
                                const SizedBox(height: 3),
                                Text(
                                  'Phương thức: $_enabledMethod',
                                  style: GoogleFonts.beVietnamPro(
                                    fontSize: 11,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text(
                  'Chọn cách bạn muốn dùng để xác nhận lần đăng nhập tiếp theo.',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 13,
                    height: 1.5,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                _MethodTile(
                  icon: Icons.sms_outlined,
                  title: 'Tin nhắn SMS',
                  subtitle: 'Xác nhận bằng số điện thoại',
                  onTap: _configureSms,
                ),
                const SizedBox(height: 12),
                _MethodTile(
                  icon: Icons.phonelink_lock_outlined,
                  title: 'Ứng dụng xác thực',
                  subtitle: 'Mô phỏng liên kết ứng dụng xác thực',
                  onTap: _configureAuthenticator,
                ),
                const SizedBox(height: 12),
                _MethodTile(
                  icon: Icons.key_outlined,
                  title: 'Mã khôi phục',
                  subtitle: 'Xem các mã khôi phục minh họa',
                  onTap: _configureRecoveryCodes,
                ),
                const SizedBox(height: 16),
                Text(
                  'Các lựa chọn trên chỉ mô phỏng giao diện; ứng dụng không gửi SMS hoặc liên kết dịch vụ bên ngoài.',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 11,
                    height: 1.45,
                    color: AppColors.outline,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: SwitchListTile.adaptive(
                    value: _isEnabled,
                    onChanged: (enabled) {
                      if (enabled) {
                        _showMessage(
                            'Chọn một phương thức phía trên để bật tính năng.');
                      } else {
                        _requestDisable();
                      }
                    },
                    title: Text(
                      _isEnabled
                          ? 'Tắt xác thực 2 yếu tố'
                          : 'Xác thực 2 yếu tố đang tắt',
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    subtitle: Text(
                      _isEnabled
                          ? 'Cần nhập mật khẩu hiện tại để tắt'
                          : 'Chọn phương thức phía trên để bật',
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 11,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    activeColor: AppColors.primary,
                  ),
                ),
              ],
            ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(message, style: GoogleFonts.beVietnamPro(fontSize: 13)),
        ),
      );
  }
}

class _MethodTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MethodTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surfaceContainerLowest,
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: Icon(icon, color: AppColors.primary, size: 26),
        title: Text(
          title,
          style: GoogleFonts.beVietnamPro(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.beVietnamPro(
            fontSize: 11,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.outline,
        ),
      ),
    );
  }
}
