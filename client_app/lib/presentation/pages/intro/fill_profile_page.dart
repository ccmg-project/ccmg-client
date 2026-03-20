import 'package:client_app/logic/controllers/auth.controller.dart';
import 'package:client_app/presentation/atoms/app_button.dart';
import 'package:client_app/config/assets/app_images.dart';
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/presentation/pages/intro/signin_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class FillProfilePage extends ConsumerStatefulWidget {
  final String email;
  final String password;

  const FillProfilePage({
    super.key,
    required this.email,
    required this.password,
  });

  @override
  ConsumerState<FillProfilePage> createState() => _FillProfilePageState();
}

class _FillProfilePageState extends ConsumerState<FillProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  DateTime? _selectedDate;
  String? _selectedGender;
  final List<String> _genders = ['Nam', 'Nữ'];

  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // VALIDATORS
  String? _validateName(String? v) {
    if (v == null || v.trim().isEmpty) return 'Họ và tên là bắt buộc';
    return null;
  }

  String? _validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Số điện thoại là bắt buộc';

    final phone = v.trim();

    if (!RegExp(r'^[0-9]+$').hasMatch(phone)) {
      return 'Chỉ được nhập số';
    }

    if (!RegExp(r'^0\d{9}$').hasMatch(phone)) {
      return 'Số điện thoại không hợp lệ';
    }

    return null;
  }

  // DATE
  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedDate ?? DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  // REGISTER
  Future<void> _onFinishSignup() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Chọn ngày sinh')));
      return;
    }

    if (_selectedGender == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Chọn giới tính')));
      return;
    }

    setState(() => _loading = true);

    try {
      await ref.read(authControllerProvider).register(
            email: widget.email,
            password: widget.password,
            userName: _nameController.text.trim(),
            bod: _selectedDate!,
            gender: _selectedGender!,
            phoneNumber: _phoneController.text.trim(),
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Đăng ký thành công')));

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SigninPage()),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đăng ký thất bại')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            onPressed: () => AppNavigator.pop(context),
            icon: const Icon(Iconsax.arrow_left,
                size: 28, color: AppColor.textpriCol),
          ),
          title: const Text(
            'Điền thông tin cá nhân',
            style: TextStyle(
              color: AppColor.textpriCol,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 12),
                _editAvt(),
                const SizedBox(height: 24),

                _textFieldFullName(),
                const SizedBox(height: 16),

                _dateOfBirthField(),
                const SizedBox(height: 16),

                _textFieldEmail(),
                const SizedBox(height: 16),

                _textFieldPhoneNum(),
                const SizedBox(height: 16),

                _genderDropdown(),
                const SizedBox(height: 30),

                AppButton(
                  content: _loading ? 'Processing...' : 'Xác nhận',
                  onPressed: _onFinishSignup,
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // UI COMPONENTS

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color),
      );

  InputDecoration _inputDecoration({
    required String hint,
    Widget? prefix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AppColor.textSecondCol),
      prefixIcon: prefix,
      filled: true,
      fillColor: AppColor.white,
      border: _border(Colors.transparent),
      enabledBorder: _border(Colors.transparent),
      focusedBorder: _border(AppColor.buttonprimaryCol),
    );
  }

  Widget _inputWrapper({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            offset: Offset(0, 1),
            blurRadius: 10,
            spreadRadius: -5,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _textFieldFullName() {
    return _inputWrapper(
      child: TextFormField(
        controller: _nameController,
        cursorColor: AppColor.buttonprimaryCol,
        style: const TextStyle(color: AppColor.textpriCol),
        decoration: _inputDecoration(
          hint: 'Họ và tên',
          prefix: const Icon(Iconsax.user, color: AppColor.textSecondCol),
        ),
        validator: _validateName,
      ),
    );
  }

  Widget _textFieldEmail() {
    return _inputWrapper(
      child: TextFormField(
        initialValue: widget.email,
        readOnly: true,
        style: const TextStyle(color: AppColor.textpriCol),
        decoration: _inputDecoration(
          hint: widget.email,
          prefix: const Icon(Iconsax.sms, color: AppColor.textSecondCol),
        ),
      ),
    );
  }

  Widget _textFieldPhoneNum() {
    return _inputWrapper(
      child: TextFormField(
        controller: _phoneController,
        keyboardType: TextInputType.phone,
        cursorColor: AppColor.buttonprimaryCol,
        style: const TextStyle(color: AppColor.textpriCol),
        decoration: _inputDecoration(
          hint: 'Số điện thoại',
          prefix: const Icon(Iconsax.call, color: AppColor.textSecondCol),
        ),
        validator: _validatePhone,
      ),
    );
  }

  Widget _dateOfBirthField() {
    return _inputWrapper(
      child: InkWell(
        onTap: _loading ? null : _selectDate,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Row(
            children: [
              const Icon(Iconsax.calendar, color: AppColor.textSecondCol),
              const SizedBox(width: 10),
              Text(
                _selectedDate == null
                    ? 'Ngày sinh'
                    : DateFormat('dd/MM/yyyy').format(_selectedDate!),
                style: TextStyle(
                  color: _selectedDate == null
                      ? AppColor.textSecondCol
                      : AppColor.textpriCol,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _genderDropdown() {
    return _inputWrapper(
      child: DropdownButtonFormField<String>(
        value: _selectedGender,
        hint: const Text('Giới tính'),
        decoration: _inputDecoration(
          hint: 'Giới tính',
          prefix: const Icon(Iconsax.user, color: AppColor.textSecondCol),
        ),
        items: _genders
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (v) => setState(() => _selectedGender = v),
        validator: (v) => v == null ? 'Chọn giới tính' : null,
      ),
    );
  }

  Widget _editAvt() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        image: DecorationImage(
          image: AssetImage(AppImages.avtPerson),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}