import 'package:client_app/core/utils/validators.dart';
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:client_app/logic/profile/providers/profile_provider.dart';
import 'package:client_app/logic/user/domain/entities/user_entity.dart';
import 'package:client_app/logic/user/providers/user_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/core/tokens/app_typography.dart';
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
    _genderController.text = GenderExtension.fromBackendValue(user.gender).label;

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

  void _submitForm() {
    FocusScope.of(context).unfocus();
    Gender gender = Gender.other;
    if (_genderController.text == Gender.male.label) gender = Gender.male;
    if (_genderController.text == Gender.female.label) gender = Gender.female;

    ref.read(editProfileNotifierProvider.notifier).updateProfile(
      name: _nameController.text,
      phoneNumber: _phoneController.text,
      gender: gender,
      birthdateStr: _birthdateController.text,
    );
  }

  void _showGenderBottomSheet() {
    SelectionBottomSheet.show(
      context,
      items: [
        {'label': Gender.male.label, 'icon': Icons.male},
        {'label': Gender.female.label, 'icon': Icons.female},
      ],
      onSelect: (label) => setState(() => _genderController.text = label),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<EditProfileState>(editProfileNotifierProvider, (previous, next) {
      if (next.isSuccess && (previous?.isSuccess != true)) {
        ref.invalidate(userProfileProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật thành công!'), backgroundColor: Colors.green, behavior: SnackBarBehavior.floating),
        );
        ref.read(editProfileNotifierProvider.notifier).resetState();
        AppNavigator.pop(context);
      }
      if (next.error != null && next.error != previous?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: ${next.error}'), backgroundColor: Colors.red, behavior: SnackBarBehavior.floating),
        );
      }
    });

    final isLoading = ref.watch(editProfileNotifierProvider).isLoading;

    return PlatformScaffold(
      backgroundColor: AppColor.appBackground,
      appBar: PlatformAppBar(
        title: Text(
          'Sửa thông tin cá nhân',
          style: AppTypography.heading2,
        ),
        material: (_, __) => MaterialAppBarData(
          backgroundColor: AppColor.appBackground,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: AppColor.gray500),
            onPressed: () => AppNavigator.pop(context),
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
                            validator: AppValidators.validatePhone,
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
                  isLoading: isLoading,
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _submitForm();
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
