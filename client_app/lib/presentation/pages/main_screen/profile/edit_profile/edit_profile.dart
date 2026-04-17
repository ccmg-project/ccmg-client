import 'package:client_app/logic/user/domain/entities/user_entity.dart';
import 'package:client_app/logic/user/providers/user_provider.dart';
import 'package:client_app/logic/auth/providers/auth_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../organisms/profile/edit_profile/profile_avatar.dart';
import '../../../../organisms/profile/edit_profile/custom_text_field.dart';
import '../../../../organisms/profile/edit_profile/date_picker_field.dart';
import '../../../../organisms/profile/edit_profile/selection_bottom_sheet.dart';
import '../../../../atoms/button/update_button.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  final UserEntity? user;
  const EditProfilePage({super.key, this.user});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _birthdateController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _genderController = TextEditingController();

  // FocusNodes
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();

  UserEntity? _originalUser;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      _populateFields(widget.user!);
    }
  }

  void _populateFields(UserEntity user) {
    _originalUser = user;
    _nameController.text = user.name;
    _emailController.text = user.email ?? '';
    _phoneController.text = user.phoneNumber ?? '';
    _genderController.text = user.gender == 'male' ? 'Nam' : (user.gender == 'female' ? 'Nữ' : '');

    if (user.bod != null) {
      _birthdateController.text =
      '${user.bod!.day}/${user.bod!.month}/${user.bod!.year}';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _birthdateController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _genderController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);
    try {
      DateTime? bod;
      if (_birthdateController.text.isNotEmpty) {
        try {
          final parts = _birthdateController.text.split('/');
          if (parts.length == 3) {
            bod = DateTime(
              int.parse(parts[2]),
              int.parse(parts[1]),
              int.parse(parts[0]),
            );
          }
        } catch (_) {}
      }

      String genderMapped = 'other';
      if (_genderController.text == 'Nam') genderMapped = 'male';
      if (_genderController.text == 'Nữ') genderMapped = 'female';

      await ref.read(updateProfileUseCaseProvider).execute(
        name: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        gender: genderMapped,
        bod: bod?.toIso8601String(),
      );

      // Refresh user profile after update
      ref.invalidate(userProfileProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Cập nhật thành công!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi khi cập nhật: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String? _validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Số điện thoại là bắt buộc';
    final phone = v.trim();
    if (!RegExp(r'^[0-9]+$').hasMatch(phone)) return 'Số điện thoại chỉ chứa chữ số';
    if (!RegExp(r'^0\d{9}$').hasMatch(phone)) return 'Số điện thoại không hợp lệ';
    return null;
  }

  void _showGenderBottomSheet() {
    SelectionBottomSheet.show(
      context,
      items: [
        {'label': 'Nam', 'icon': Icons.male},
        {'label': 'Nữ', 'icon': Icons.female},
      ],
      onSelect: (label) => setState(() => _genderController.text = label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PlatformScaffold(
      backgroundColor: AppColor.appBackground,
      appBar: PlatformAppBar(
        title: const Text(
          'Sửa thông tin cá nhân',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 25),
        ),
        material: (_, __) => MaterialAppBarData(
          backgroundColor: AppColor.appBackground,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF64748B)),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      body: Material(
        color: Colors.transparent,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(vertical: 20.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ProfileAvatar(
                            name: _nameController.text,
                            onAvatarTap: () => print('Change Avatar Tapped'),
                          ),
                          SizedBox(height: 30.h),
                          CustomTextField(
                            controller: _nameController,
                            focusNode: _nameFocus,
                            labelText: 'Họ và Tên',
                            hintText: 'Nhập họ tên',
                            prefixIcon: Icons.person_outline,
                            validator: (v) => v?.isEmpty ?? true ? 'Vui lòng nhập họ tên' : null,
                          ),
                          SizedBox(height: 20.h),
                          DatePickerField(
                            controller: _birthdateController,
                            labelText: 'Ngày sinh',
                            hintText: 'Ngày sinh',
                          ),
                          SizedBox(height: 20.h),
                          CustomTextField(
                            controller: _emailController,
                            labelText: 'Email',
                            hintText: 'Email',
                            prefixIcon: Icons.email_outlined,
                            readOnly: true, // Email thường không cho sửa trực tiếp
                          ),
                          SizedBox(height: 20.h),
                          CustomTextField(
                            controller: _phoneController,
                            focusNode: _phoneFocus,
                            labelText: 'Số điện thoại',
                            hintText: 'Số điện thoại',
                            prefixIcon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            validator: _validatePhone,
                          ),
                          SizedBox(height: 20.h),
                          CustomTextField(
                            controller: _genderController,
                            labelText: 'Giới tính',
                            hintText: 'Giới tính',
                            prefixIcon: Icons.wc_outlined,
                            readOnly: true,
                            onTap: _showGenderBottomSheet,
                            suffixIcon: Icons.arrow_drop_down,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                UpdateButton(
                  isLoading: _isLoading,
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _updateProfile();
                    }
                  },
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}