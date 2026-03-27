import 'dart:io' show Platform;
import 'package:client_app/logic/controllers/user.controller.dart';
import 'package:client_app/logic/models/user.model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EditProfilePage extends StatefulWidget {
  final UserModel? user;
  const EditProfilePage({super.key, this.user});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  String? _validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Số điện thoại là bắt buộc';
    }

    final phone = v.trim();

    // Chỉ cho phép số
    if (!RegExp(r'^[0-9]+$').hasMatch(phone)) {
      return 'Số điện thoại chỉ được chứa chữ số';
    }

    // SĐT 10 số, bắt đầu bằng 0
    if (!RegExp(r'^0\d{9}$').hasMatch(phone)) {
      return 'Số điện thoại không hợp lệ';
    }

    return null;
  }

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

  // Original User Data for restoration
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
        // When focused: If content matches original, clear it to let user type new
        final original = getOriginal();
        if (original != null && controller.text == original) {
          controller.text = '';
        }
      } else {
        // When unfocused: If content is empty, restore original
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
    _originalUser = user; // Store original for restoration logic
    _uid = user.uid;
    _nameController.text = user.userName;
    _nicknameController.text = user.nickname ?? '';

    if (user.bod != null) {
      _birthdateController.text =
          '${user.bod!.day}/${user.bod!.month}/${user.bod!.year}';
    }

    _emailController.text = user.email;
    _phoneController.text = user.phoneNumber ?? '';
    _genderController.text = user.gender ?? '';
    _occupationController.text = user.occupation ?? '';
  }

  // ... (LoadUserProfile code remains similar, ensure it calls _populateFields)
  Future<void> _loadUserProfile() async {
    setState(() => _isLoading = true);
    try {
      final user = await UserController().getProfile();
      if (user != null) {
        if (mounted) {
          setState(() {
            _populateFields(user);
          });
        }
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

  // ... _updateProfile ...

  // ... Widgets ...

  Widget _buildCustomTextField({
    required TextEditingController controller,
    required String labelText,
    required String hintText,
    FocusNode? focusNode,
    IconData? prefixIcon,
    IconData? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Title nhỏ
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
          child: Text(
            labelText,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
            ),
          ),
        ),

        // 2. Ô Input
        Material(
          color: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: TextFormField(
              controller: controller,
              focusNode: focusNode,
              readOnly: readOnly,
              onTap: onTap,
              keyboardType: keyboardType,
              validator: validator,

              // CHÌA KHÓA Ở ĐÂY: Tự động kiểm tra lỗi khi người dùng đang gõ
              // Sau khi đã bấm nút Submit một lần, nó sẽ tự check để đổi từ Đỏ sang Xanh ngay lập tức
              autovalidateMode: AutovalidateMode.onUserInteraction,

              style: TextStyle(color: const Color(0xFF1E293B), fontSize: 16.sp),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 14.sp,
                ),
                filled: true,
                fillColor: Colors.white,

                prefixIcon: prefixIcon != null
                    ? Icon(
                        prefixIcon,
                        color: AppColor.primaryBlue.withValues(alpha: 0.6),
                        size: 20.sp,
                      )
                    : null,
                suffixIcon: suffixIcon != null
                    ? Icon(
                        suffixIcon,
                        color: AppColor.primaryBlue.withValues(alpha: 0.6),
                        size: 20.sp,
                      )
                    : null,

                // Viền khi bình thường (Xanh nhạt)
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: BorderSide(
                    color: AppColor.primaryBlue.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),

                // Viền khi đang gõ (Xanh đậm)
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: BorderSide(
                    color: AppColor.primaryBlue.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),

                // Viền khi có lỗi (Đỏ)
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: const BorderSide(
                    color: Colors.redAccent,
                    width: 1,
                  ),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.r),
                  borderSide: const BorderSide(
                    color: Colors.redAccent,
                    width: 1.5,
                  ),
                ),

                errorStyle: TextStyle(fontSize: 12.sp, color: Colors.redAccent),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 18.h,
                ),
                isDense: true,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _updateProfile() async {
    if (_uid == null) return;

    setState(() => _isLoading = true);
    try {
      // Parse BOD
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
        uid: _uid!,
        userName: _nameController.text.isEmpty && _originalUser != null
            ? _originalUser!.userName
            : _nameController.text,
        email: _emailController
            .text, // Email thường không cho sửa, nhưng API đang cho phép
        nickname: _nicknameController.text.isEmpty && _originalUser != null
            ? _originalUser!.nickname
            : _nicknameController.text,
        phoneNumber: _phoneController.text.isEmpty && _originalUser != null
            ? _originalUser!.phoneNumber
            : _phoneController.text,
        gender: _genderController.text,
        occupation: _occupationController.text,
        bod: bod,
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

  Future<void> _selectDate(BuildContext context) async {
    if (Platform.isIOS) {
      showCupertinoModalPopup(
        context: context,
        builder: (_) => Container(
          height: 270.h,
          color: Colors.white,
          child: Column(
            children: [
              SizedBox(
                height: 200.h,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: DateTime.now(),
                  maximumDate: DateTime.now(),
                  minimumDate: DateTime(1900),
                  onDateTimeChanged: (val) {
                    setState(() {
                      _birthdateController.text =
                          '${val.day}/${val.month}/${val.year}';
                    });
                  },
                ),
              ),
              CupertinoButton(
                child: const Text('Xong'),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      );
    } else {
      final date = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(1900),
        lastDate: DateTime.now(),
        builder: (context, child) => Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColor.primaryBlue),
          ),
          child: child!,
        ),
      );
      if (date != null) {
        setState(() {
          _birthdateController.text = '${date.day}/${date.month}/${date.year}';
        });
      }
    }
  }

  void _showGenderBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildBottomSheetContainer([
        {'label': 'Nam', 'icon': Icons.male},
        {'label': 'Nữ', 'icon': Icons.female},
      ], (label) => _genderController.text = label),
    );
  }

  void _showOccupationBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      // Cần chỉnh lại nội dung cho phù hợp với Bất động sản
      builder: (context) => _buildBottomSheetContainer([
        {'label': 'Môi giới BĐS', 'icon': Icons.apartment_outlined},
        {'label': 'Đầu tư BĐS', 'icon': Icons.account_balance_wallet_outlined},
        {'label': 'Thẩm định viên', 'icon': Icons.grading_outlined},
        {'label': 'Pháp lý BĐS', 'icon': Icons.gavel_outlined},
        {'label': 'Khác', 'icon': Icons.more_horiz},
      ], (label) => _occupationController.text = label),
    );
  }

  Widget _buildBottomSheetContainer(
    List<Map<String, dynamic>> items,
    Function(String) onSelect,
  ) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.symmetric(vertical: 8.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            ...items.map(
              (item) => _buildBottomSheetTile(item['label'], item['icon'], () {
                setState(() => onSelect(item['label']));
                Navigator.pop(context);
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSheetTile(
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 4.h),
      leading: Icon(icon, color: AppColor.primaryBlue, size: 24),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Color(0xFF1E293B),
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey.shade400,
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: Colors.grey.shade100),
      ),
      tileColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PlatformScaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Nền xám nhạt hơn
      appBar: PlatformAppBar(
        title: const Text(
          'Chỉnh sửa thông tin cá nhân',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        material: (_, __) => MaterialAppBarData(
          backgroundColor: Colors.white,
          elevation: 2,
          shadowColor: Colors.black.withValues(alpha: 0.05),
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
                      // scrollDirection: Axis.vertical,
                      padding: EdgeInsets.symmetric(vertical: 20.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ---- Avatar ----
                          Center(
                            child: Column(
                              children: [
                                Stack(
                                  alignment: Alignment.bottomRight,
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(4.w),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: [
                                            AppColor.primaryBlue.withValues(
                                              alpha: 0.1,
                                            ),
                                            AppColor.primaryBlue.withValues(
                                              alpha: 0.05,
                                            ),
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.08,
                                            ),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: CircleAvatar(
                                        radius: 55.r,
                                        backgroundColor: Colors.white,
                                        child: CircleAvatar(
                                          radius: 50.r,
                                          backgroundColor: AppColor.primaryBlue
                                              .withValues(alpha: 0.1),
                                          child: Text(
                                            _nameController.text.isNotEmpty
                                                ? _nameController.text[0]
                                                      .toUpperCase()
                                                : (_originalUser
                                                              ?.userName
                                                              .isNotEmpty ==
                                                          true
                                                      ? _originalUser!
                                                            .userName[0]
                                                            .toUpperCase()
                                                      : 'U'),
                                            style: const TextStyle(
                                              fontSize: 40,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF1E293B),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: -5,
                                      right: -5,
                                      child: GestureDetector(
                                        onTap: () {},
                                        child: Container(
                                          padding: EdgeInsets.all(8.w),
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black26,
                                                blurRadius: 8,
                                                offset: Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: InkWell(
                                            onTap: () {
                                              // Add your image selection logic here
                                              print('Change Avatar Tapped');
                                            },
                                            child: const Icon(
                                              Icons.camera_alt_outlined,
                                              color: AppColor.primaryBlue,
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'Chọn ảnh đại diện',
                                  style: TextStyle(
                                    color: AppColor.primaryBlue,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 30.h),
                                _buildCustomTextField(
                                  controller: _nameController,
                                  focusNode: _nameFocus,
                                  labelText: 'Họ và Tên đầy đủ',
                                  hintText:
                                      _originalUser?.userName ??
                                      'Họ và Tên đầy đủ',
                                  prefixIcon: Icons.person_outline,
                                  validator: (v) => v?.isEmpty ?? true
                                      ? 'Vui lòng nhập họ tên'
                                      : null,
                                ),
                                SizedBox(height: 8.h),
                                _buildCustomTextField(
                                  controller: _birthdateController,
                                  labelText: 'Ngày sinh',
                                  hintText: 'Ngày sinh',
                                  prefixIcon: Icons.calendar_today_outlined,
                                  readOnly: true,
                                  onTap: () => _selectDate(context),
                                  suffixIcon: Icons.arrow_drop_down,
                                ),
                                SizedBox(height: 8.h),
                                _buildCustomTextField(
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
                                SizedBox(height: 8.h),
                                _buildCustomTextField(
                                  controller: _phoneController,
                                  focusNode: _phoneFocus,
                                  labelText: 'Số điện thoại',
                                  hintText:
                                      _originalUser?.phoneNumber ??
                                      'Số điện thoại',
                                  prefixIcon: Icons.phone_outlined,
                                  keyboardType: TextInputType.phone,
                                  validator: _validatePhone,
                                ),
                                SizedBox(height: 8.h),
                                _buildCustomTextField(
                                  controller: _genderController,
                                  hintText: 'Giới tính',
                                  labelText: 'Giới tính',
                                  prefixIcon: Icons.wc_outlined,
                                  readOnly: true,
                                  onTap: _showGenderBottomSheet,
                                  suffixIcon: Icons.arrow_drop_down,
                                ),
                                SizedBox(height: 16.h),
                                // _buildCustomTextField(
                                //   controller: _occupationController,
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

                          // ---- Form Fields ----

                          // _buildCustomTextField(
                          //   controller: _nicknameController,
                          //   focusNode: _nicknameFocus,
                          //   hintText: _originalUser?.nickname ?? 'Biệt danh',
                          //   prefixIcon: Icons.alternate_email_outlined,
                          // ),
                          // SizedBox(height: 16.h),
                        ],
                      ),
                    ),
                  ),
                ),
                // ✅ NÚT CẬP NHẬT
                InkWell(
                  onTap: _isLoading
                      ? null
                      : () {
                          if (_formKey.currentState!.validate()) {
                            _updateProfile();
                          }
                        },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      vertical: 12.h,
                      horizontal: 20.w,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.primaryBlue,
                      borderRadius: BorderRadius.circular(16.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      "Lưu thay đổi",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
