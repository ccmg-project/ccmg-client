import 'dart:io' show Platform;
import 'package:client_app/controllers/user.controller.dart';
import 'package:client_app/logic/controllers/user.controller.dart';
import 'package:client_app/logic/models/user.model.dart';
import 'package:client_app/models/user.model.dart';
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

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _birthController = TextEditingController();
  final _genderController = TextEditingController();

  bool _loading = false;
  String? _uid;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  void _initData() async {
    setState(() => _loading = true);

    try {
      final user = widget.user ?? await UserController().getProfile();

      if (user != null) {
        _uid = user.uid;
        _nameController.text = user.userName;
        _emailController.text = user.email;
        _phoneController.text = user.phoneNumber ?? '';
        _genderController.text = user.gender ?? '';

        if (user.bod != null) {
          _birthController.text =
              '${user.bod!.day}/${user.bod!.month}/${user.bod!.year}';
        }
      }
    } catch (e) {
      debugPrint("Load profile error: $e");
    }

    if (mounted) setState(() => _loading = false);
  }

  // ================= VALIDATE =================
  String? _validatePhone(String? v) {
    if (v == null || v.isEmpty) return "Nhập số điện thoại";
    if (!RegExp(r'^0\d{9}$').hasMatch(v)) return "SĐT không hợp lệ";
    return null;
  }

  // ================= UPDATE =================
  Future<void> _update() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      DateTime? bod;

      if (_birthController.text.isNotEmpty) {
        final parts = _birthController.text.split('/');
        if (parts.length == 3) {
          bod = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
        }
      }

      final user = UserModel(
        uid: _uid!,
        userName: _nameController.text,
        email: _emailController.text,
        phoneNumber: _phoneController.text,
        gender: _genderController.text,
        bod: bod,
      );

      await UserController().updateUserProfile(user);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cập nhật thành công")),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi: $e")),
      );
    }

    if (mounted) setState(() => _loading = false);
  }

  // ================= DATE =================
  Future<void> _pickDate() async {
    if (Platform.isIOS) {
      showCupertinoModalPopup(
        context: context,
        builder: (_) => Container(
          height: 250,
          color: Colors.white,
          child: CupertinoDatePicker(
            mode: CupertinoDatePickerMode.date,
            onDateTimeChanged: (date) {
              setState(() {
                _birthController.text =
                    '${date.day}/${date.month}/${date.year}';
              });
            },
          ),
        ),
      );
    } else {
      final date = await showDatePicker(
        context: context,
        firstDate: DateTime(1900),
        lastDate: DateTime.now(),
        initialDate: DateTime.now(),
      );

      if (date != null) {
        setState(() {
          _birthController.text =
              '${date.day}/${date.month}/${date.year}';
        });
      }
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return PlatformScaffold(
      appBar: PlatformAppBar(
        title: const Text("Chỉnh sửa hồ sơ"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                children: [
                  Expanded(
                    child: Form(
                      key: _formKey,
                      child: ListView(
                        children: [
                          _input("Họ tên", _nameController),
                          _input("Email", _emailController,
                              type: TextInputType.emailAddress),
                          _input("SĐT", _phoneController,
                              type: TextInputType.phone,
                              validator: _validatePhone),
                          _input(
                            "Ngày sinh",
                            _birthController,
                            readOnly: true,
                            onTap: _pickDate,
                          ),
                          _input("Giới tính", _genderController),
                        ],
                      ),
                    ),
                  ),

                  // BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _update,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.primaryBlue,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                      child: const Text(
                        "Lưu thay đổi",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // ================= INPUT =================
  Widget _input(
    String label,
    TextEditingController controller, {
    TextInputType type = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        readOnly: readOnly,
        onTap: onTap,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      ),
    );
  }
}