import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viet_du_ky/providers/auth_controller.dart';
import 'package:viet_du_ky/providers/profile_controller.dart';
import 'package:viet_du_ky/services/auth_service.dart';
import 'package:viet_du_ky/utils/app_colors.dart';

class ContactInfoView extends StatefulWidget {
  const ContactInfoView({super.key});

  @override
  State<ContactInfoView> createState() => _ContactInfoViewState();
}

class _ContactInfoViewState extends State<ContactInfoView> {
  late final TextEditingController _nameController;
  late final TextEditingController _titleController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = AuthController.instance.currentUser;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _titleController = TextEditingController(text: user?.title ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveContactInfo() async {
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    if (!AuthService.isValidEmail(email)) {
      _showMessage('Email không đúng định dạng.');
      return;
    }
    if (!AuthService.isValidPhone(phone)) {
      _showMessage('Số điện thoại cần có 10 chữ số hoặc mã quốc gia +84.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final saved = await ProfileController.instance.updateContactInfo(
        email: email,
        phone: phone,
      );
      if (!mounted) return;
      _showMessage(
        saved
            ? 'Đã cập nhật thông tin liên hệ.'
            : 'Email hoặc số điện thoại đã được tài khoản khác sử dụng.',
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(
          'Thông tin liên hệ',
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
          Text(
            'Tên và danh hiệu được giữ nguyên. Bạn chỉ có thể cập nhật email và số điện thoại.',
            style: GoogleFonts.beVietnamPro(
              fontSize: 13,
              height: 1.5,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          _buildField(
            controller: _nameController,
            label: 'Họ và tên',
            icon: Icons.person_outline_rounded,
            readOnly: true,
          ),
          const SizedBox(height: 14),
          _buildField(
            controller: _titleController,
            label: 'Danh hiệu',
            icon: Icons.auto_awesome_outlined,
            readOnly: true,
          ),
          const SizedBox(height: 14),
          _buildField(
            controller: _phoneController,
            label: 'Số điện thoại',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          _buildField(
            controller: _emailController,
            label: 'Email',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveContactInfo,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.onPrimary,
                      ),
                    )
                  : Text(
                      'Lưu thông tin',
                      style: GoogleFonts.beVietnamPro(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool readOnly = false,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: keyboardType,
      style: GoogleFonts.beVietnamPro(
        fontSize: 14,
        color: readOnly ? AppColors.onSurfaceVariant : AppColors.onSurface,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: AppColors.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
