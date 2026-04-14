import 'package:client_app/logic/controllers/user.controller.dart';
import 'package:client_app/logic/models/user.model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../organisms/profile/edit_profile/profile_avatar.dart';
import '../../../../organisms/profile/edit_profile/custom_text_field.dart';
import '../../../../organisms/profile/edit_profile/date_picker_field.dart';
import '../../../../organisms/profile/edit_profile/selection_bottom_sheet.dart';
import '../../../../atoms/button/update_button.dart';

class EditProfilePage extends StatefulWidget {
  final UserModel? user;
  const EditProfilePage({super.key, this.user});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _nicknameController = TextEditingController();
  final _birthdateController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _genderController = TextEditingController();
  final _occupationController = TextEditingController();

  // FocusNodes
  final _nameFocus = FocusNode();
  final _nicknameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();

  // Original User Data
  UserModel? _originalUser;

  bool _isLoading = false;
  String? _uid;

  @override
  void initState() {
    super.initState();
    _setupFocusListeners();
    if (widget.user != null) {
      _populateFields(widget.user!);
    } else {
      _loadUserProfile();
    }
  }

  void _setupFocusListeners() {
    _addFocusListener(
      _nameFocus,
      _nameController,
          () => _originalUser?.userName,
    );
    _addFocusListener(
      _nicknameFocus,
      _nicknameController,
          () => _originalUser?.nickname ?? '',
    );
    _addFocusListener(
      _emailFocus,
      _emailController,
          () => _originalUser?.email,
    );
    _addFocusListener(
      _phoneFocus,
      _phoneController,
          () => _originalUser?.phoneNumber ?? '',
    );
  }

  void _addFocusListener(
      FocusNode node,
      TextEditingController controller,
      String? Function() getOriginal,
      ) {
    node.addListener(() {
      if (node.hasFocus) {
        final original = getOriginal();
        if (original != null && controller.text == original) {
          controller.text = '';
        }
      } else {
        if (controller.text.isEmpty) {
          final original = getOriginal();
          if (original != null) {
            controller.text = original;
          }
        }
      }
    });
  }

  void _populateFields(UserModel user) {
    _originalUser = user;
    _uid = user.uid;
    _nameController.text = user.userName;
    _nicknameController.text = user.nickname ?? '';

    if (user.bod != null && user.bod!.isNotEmpty) {
      try {
        final parsedDate = DateTime.parse(user.bod!);
        _birthdateController.text = '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}';
      } catch (_) {
        _birthdateController.text = user.bod!;
      }
    }

    _emailController.text = user.email;
    _phoneController.text = user.phoneNumber ?? '';
    _genderController.text = user.gender ?? '';
    _occupationController.text = user.occupation ?? '';
  }

  Future<void> _loadUserProfile() async {
    setState(() => _isLoading = true);
    try {
      final user = await UserController().getProfile();
      if (user != null && mounted) {
        setState(() {
          _populateFields(user);
        });
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể tải thông tin profile: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nicknameController.dispose();
    _birthdateController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _genderController.dispose();
    _occupationController.dispose();

    _nameFocus.dispose();
    _nicknameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    if (_uid == null) return;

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

      final updatedUser = UserModel(
        id: _uid!,
        name: _nameController.text.isEmpty && _originalUser != null
            ? _originalUser!.userName
            : _nameController.text,
        email: _emailController.text,
        nickname: _nicknameController.text.isEmpty && _originalUser != null
            ? _originalUser!.nickname
            : _nicknameController.text,
        phoneNumber: _phoneController.text.isEmpty && _originalUser != null
            ? _originalUser!.phoneNumber
            : _phoneController.text,
        gender: _genderController.text,
        occupation: _occupationController.text,
        bod: bod?.toIso8601String(),
      );

      await UserController().updateUserProfile(updatedUser);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Cập nhật thành công!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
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
    if (v == null || v.trim().isEmpty) {
      return 'Số điện thoại là bắt buộc';
    }

    final phone = v.trim();

    if (!RegExp(r'^[0-9]+$').hasMatch(phone)) {
      return 'Số điện thoại chỉ được chứa chữ số';
    }

    if (!RegExp(r'^0\d{9}$').hasMatch(phone)) {
      return 'Số điện thoại không hợp lệ';
    }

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

  // void _showOccupationBottomSheet() {
  //   SelectionBottomSheet.show(
  //     context,
  //     items: [
  //       {'label': 'Môi giới BĐS', 'icon': Icons.apartment_outlined},
  //       {'label': 'Đầu tư BĐS', 'icon': Icons.account_balance_wallet_outlined},
  //       {'label': 'Thẩm định viên', 'icon': Icons.grading_outlined},
  //       {'label': 'Pháp lý BĐS', 'icon': Icons.gavel_outlined},
  //       {'label': 'Khác', 'icon': Icons.more_horiz},
  //     ],
  //     onSelect: (label) => setState(() => _occupationController.text = label),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return PlatformScaffold(
      backgroundColor: AppColor.appBackground,
      appBar: PlatformAppBar(
        title: const Text(
          'Sửa thông tin cá nhân',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 25,
          ),
        ),
        material: (_, __) => MaterialAppBarData(
          backgroundColor: AppColor.appBackground,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF64748B)),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        cupertino: (_, __) => CupertinoNavigationBarData(
          backgroundColor: Colors.white,
          leading: CupertinoNavigationBarBackButton(
            color: const Color(0xFF64748B),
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
                            onAvatarTap: () {
                              // Add image selection logic
                              print('Change Avatar Tapped');
                            },
                          ),
                          SizedBox(height: 30.h),
                          CustomTextField(
                            controller: _nameController,
                            focusNode: _nameFocus,
                            labelText: 'Họ và Tên',
                            hintText: _originalUser?.userName ??
                                'Họ và Tên',
                            prefixIcon: Icons.person_outline,
                            validator: (v) => v?.isEmpty ?? true
                                ? 'Vui lòng nhập họ tên'
                                : null,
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
                            focusNode: _emailFocus,
                            labelText: 'Email',
                            hintText: _originalUser?.email ?? 'Email',
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Vui lòng nhập email';
                              }
                              if (!RegExp(
                                r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                              ).hasMatch(value)) {
                                return 'Email không hợp lệ';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 20.h),
                          CustomTextField(
                            controller: _phoneController,
                            focusNode: _phoneFocus,
                            labelText: 'Số điện thoại',
                            hintText: _originalUser?.phoneNumber ??
                                'Số điện thoại',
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
                          // SizedBox(height: 8.h),
                          // CustomTextField(
                          //   controller: _occupationController,
                          //   labelText: 'Nghề nghiệp',
                          //   hintText: 'Nghề nghiệp',
                          //   prefixIcon: Icons.work_outline,
                          //   readOnly: true,
                          //   onTap: _showOccupationBottomSheet,
                          //   suffixIcon: Icons.arrow_drop_down,
                          // ),
                          // SizedBox(height: 50.h),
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