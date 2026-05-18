import 'dart:io';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/user/providers/user_provider.dart';
import 'package:client_app/logic/profile/providers/profile_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:dio/dio.dart';

class RegistrationFormPage extends ConsumerStatefulWidget {
  const RegistrationFormPage({super.key});

  @override
  ConsumerState<RegistrationFormPage> createState() => _RegistrationFormPageState();
}

class _RegistrationFormPageState extends ConsumerState<RegistrationFormPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = true;

  // Controllers for all fields
  final TextEditingController _kinhGuiController = TextEditingController();
  final TextEditingController _hoTenController = TextEditingController();
  final TextEditingController _ngaySinhController = TextEditingController();
  final TextEditingController _noiSinhController = TextEditingController();
  final TextEditingController _quocTichController = TextEditingController();
  final TextEditingController _idNumberController = TextEditingController();
  final TextEditingController _idDateController = TextEditingController();
  final TextEditingController _idPlaceController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _qualificationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchProfileData();
  }

  Future<void> _fetchProfileData() async {
    setState(() => _isLoading = true);
    
    try {
      // Mocking a real API call using Dio
      // In a real app, you would use your repository or provider
      // final dio = Dio();
      // final response = await dio.get('https://api.ccmg.vn/v1/profile');
      
      // For demonstration, we use data from userProfileProvider (simulated sync)
      // Since we are in initState, we can't watch directly, but we can read once
      // Wait for a small frame to ensure provider is ready
      await Future.delayed(const Duration(milliseconds: 500));
      
      final userAsync = ref.read(userProfileProvider);
      userAsync.whenData((user) {
        _hoTenController.text = user.name;
        _phoneController.text = user.phoneNumber ?? '';
        if (user.bod != null) {
          _ngaySinhController.text = DateFormat('dd/MM/yyyy').format(user.bod!);
        }
      });

      // Default values for other fields
      _kinhGuiController.text = "Sở Xây dựng TP. Hồ Chí Minh";
      _quocTichController.text = "Việt Nam";
      
    } catch (e) {
      debugPrint("Error fetching profile: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _kinhGuiController.dispose();
    _hoTenController.dispose();
    _ngaySinhController.dispose();
    _noiSinhController.dispose();
    _quocTichController.dispose();
    _idNumberController.dispose();
    _idDateController.dispose();
    _idPlaceController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _qualificationController.dispose();
    super.dispose();
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        content: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: const Color(0xFF2D2D2D),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(4.w),
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, color: Colors.white, size: 14.w),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _validateAndPrint() async {
    // Validation
    if (_hoTenController.text.isEmpty) return _showErrorSnackBar('Vui lòng nhập Họ và tên');
    if (_ngaySinhController.text.isEmpty) return _showErrorSnackBar('Vui lòng nhập Ngày tháng năm sinh');
    if (_noiSinhController.text.isEmpty) return _showErrorSnackBar('Vui lòng nhập Nơi sinh');
    if (_quocTichController.text.isEmpty) return _showErrorSnackBar('Vui lòng nhập Quốc tịch');
    if (_idNumberController.text.isEmpty) return _showErrorSnackBar('Vui lòng nhập số CMND/CCCD');
    if (_addressController.text.isEmpty) return _showErrorSnackBar('Vui lòng nhập Địa chỉ thường trú');
    if (_phoneController.text.isEmpty) return _showErrorSnackBar('Vui lòng nhập Điện thoại liên hệ');

    await _generatePDF();
  }

  Future<void> _generatePDF() async {
    final pdf = pw.Document();

    // Use a font that supports Vietnamese characters
    final font = await PdfGoogleFonts.interRegular();
    final fontBold = await PdfGoogleFonts.interBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Align(
                alignment: pw.Alignment.topRight,
                child: pw.Text("PHỤ LỤC XXI", style: pw.TextStyle(font: fontBold, fontSize: 10)),
              ),
              pw.SizedBox(height: 5),
              pw.Center(
                child: pw.Text("MẪU ĐƠN ĐĂNG KÝ DỰ THI SÁT HẠCH CẤP CHỨNG CHỈ HÀNH NGHỀ MÔI GIỚI\nBẤT ĐỘNG SẢN",
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(font: fontBold, fontSize: 11)),
              ),
              pw.SizedBox(height: 2),
              pw.Center(
                child: pw.Text("(Kèm theo Nghị định số 96/2024/NĐ-CP ngày 24 tháng 7 năm 2024 của Chính phủ)",
                  style: pw.TextStyle(font: font, fontSize: 8, fontStyle: pw.FontStyle.italic)),
              ),
              pw.SizedBox(height: 20),
              
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Container(
                    width: 80,
                    height: 100,
                    decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.5)),
                    child: pw.Center(child: pw.Text("(Ảnh 4x6)", style: pw.TextStyle(font: font, fontSize: 8))),
                  ),
                  pw.Column(
                    children: [
                      pw.Text("CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM", style: pw.TextStyle(font: fontBold, fontSize: 10)),
                      pw.Text("Độc lập - Tự do - Hạnh phúc", style: pw.TextStyle(font: fontBold, fontSize: 10, decoration: pw.TextDecoration.underline)),
                      pw.SizedBox(height: 10),
                      pw.Text("Ngày ..... tháng ..... năm .....", style: pw.TextStyle(font: font, fontSize: 10, fontStyle: pw.FontStyle.italic)),
                    ]
                  )
                ]
              ),

              pw.SizedBox(height: 30),
              pw.Center(
                child: pw.Text("ĐĂNG KÝ DỰ THI SÁT HẠCH CẤP CHỨNG CHỈ HÀNH NGHỀ MÔI GIỚI\nBẤT ĐỘNG SẢN",
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(font: fontBold, fontSize: 12)),
              ),

              pw.SizedBox(height: 20),
              pw.Row(children: [
                pw.Text("Kính gửi: ", style: pw.TextStyle(font: fontBold, fontSize: 10)),
                pw.Text(_kinhGuiController.text, style: pw.TextStyle(font: font, fontSize: 10)),
              ]),

              pw.SizedBox(height: 15),
              _pdfRow(font, fontBold, "1. Họ và tên: ", _hoTenController.text),
              _pdfRow(font, fontBold, "2. Ngày, tháng, năm sinh: ", _ngaySinhController.text),
              _pdfRow(font, fontBold, "3. Nơi sinh: ", _noiSinhController.text),
              _pdfRow(font, fontBold, "4. Quốc tịch: ", _quocTichController.text),
              pw.Text("5. CMND/CCCD/Thẻ căn cước theo quy định pháp luật về căn cước hoặc hộ chiếu", style: pw.TextStyle(font: fontBold, fontSize: 10)),
              pw.Row(children: [
                pw.Text("số: ", style: pw.TextStyle(font: font, fontSize: 10)),
                pw.Text(_idNumberController.text, style: pw.TextStyle(font: font, fontSize: 10)),
                pw.SizedBox(width: 20),
                pw.Text("cấp ngày: ", style: pw.TextStyle(font: font, fontSize: 10)),
                pw.Text(_idDateController.text, style: pw.TextStyle(font: font, fontSize: 10)),
              ]),
              pw.Row(children: [
                pw.Text("tại: ", style: pw.TextStyle(font: font, fontSize: 10)),
                pw.Text(_idPlaceController.text, style: pw.TextStyle(font: font, fontSize: 10)),
              ]),
              _pdfRow(font, fontBold, "6. Địa chỉ thường trú: ", _addressController.text),
              _pdfRow(font, fontBold, "7. Điện thoại liên hệ: ", _phoneController.text),
              pw.Text("8. Trình độ chuyên môn:", style: pw.TextStyle(font: fontBold, fontSize: 10)),
              pw.Text("- Văn bằng, chứng chỉ đã được cấp: (tốt nghiệp trung học phổ thông trở lên)", style: pw.TextStyle(font: font, fontSize: 10)),
              pw.Text(_qualificationController.text, style: pw.TextStyle(font: font, fontSize: 10)),

              pw.SizedBox(height: 20),
              pw.Text("Tôi xin đăng ký dự thi sát hạch để được cấp chứng chỉ hành nghề môi giới bất động sản.",
                style: pw.TextStyle(font: font, fontSize: 10)),

              pw.SizedBox(height: 40),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  children: [
                    pw.Text("Người làm đơn", style: pw.TextStyle(font: fontBold, fontSize: 10)),
                    pw.Text("(Ký và ghi rõ họ tên)", style: pw.TextStyle(font: font, fontSize: 9, fontStyle: pw.FontStyle.italic)),
                    pw.SizedBox(height: 40),
                    pw.Text(_hoTenController.text, style: pw.TextStyle(font: fontBold, fontSize: 10)),
                  ]
                )
              )
            ],
          );
        },
      ),
    );

    await Printing.sharePdf(bytes: await pdf.save(), filename: 'phieu_dang_ky_${_hoTenController.text}.pdf');
  }

  pw.Widget _pdfRow(pw.Font font, pw.Font fontBold, String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: pw.TextStyle(font: fontBold, fontSize: 10)),
          pw.Expanded(child: pw.Text(value, style: pw.TextStyle(font: font, fontSize: 10))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Phiếu đăng ký",
          style: TextStyle(
            color: Colors.black,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Inter',
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.black),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          SizedBox(width: 10.w),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                SingleChildScrollView(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    children: [
                      _buildA4Form(),
                      SizedBox(height: 100.h), // Space for bottom buttons
                    ],
                  ),
                ),
                _buildBottomActions(),
              ],
            ),
    );
  }

  Widget _buildA4Form() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 35.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Text("PHỤ LỤC XXI", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10.sp)),
          ),
          SizedBox(height: 5.h),
          Center(
            child: Text(
              "MẪU ĐƠN ĐĂNG KÝ DỰ THI SÁT HẠCH CẤP CHỨNG CHỈ HÀNH NGHỀ MÔI GIỚI BẤT ĐỘNG SẢN",
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.sp),
            ),
          ),
          Center(
            child: Text(
              "(Kèm theo Nghị định số 96/2024/NĐ-CP ngày 24 tháng 7 năm 2024 của Chính phủ)",
              textAlign: TextAlign.center,
              style: TextStyle(fontStyle: FontStyle.italic, fontSize: 8.sp),
            ),
          ),
          SizedBox(height: 25.h),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 70.w,
                height: 90.h,
                decoration: BoxDecoration(border: Border.all(color: Colors.black45, width: 0.5)),
                child: Center(child: Text("(Ảnh 4x6)", style: TextStyle(fontSize: 8.sp))),
              ),
              Column(
                children: [
                  Text("CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10.sp)),
                  Text("Độc lập - Tự do - Hạnh phúc", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10.sp, decoration: TextDecoration.underline)),
                  SizedBox(height: 10.h),
                  Text("Ngày ..... tháng ..... năm .....", style: TextStyle(fontStyle: FontStyle.italic, fontSize: 10.sp)),
                ],
              ),
            ],
          ),

          SizedBox(height: 30.h),
          Center(
            child: Text(
              "ĐĂNG KÝ DỰ THI SÁT HẠCH CẤP CHỨNG CHỈ HÀNH NGHỀ MÔI GIỚI BẤT ĐỘNG SẢN",
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.sp),
            ),
          ),
          
          SizedBox(height: 20.h),
          _buildFormRow("Kính gửi: ", _kinhGuiController, isBold: true),
          SizedBox(height: 15.h),
          _buildFormRow("1. Họ và tên: ", _hoTenController),
          _buildFormRow("2. Ngày, tháng, năm sinh: ", _ngaySinhController),
          _buildFormRow("3. Nơi sinh: ", _noiSinhController),
          _buildFormRow("4. Quốc tịch: ", _quocTichController),
          
          Text("5. CMND/CCCD/Thẻ căn cước theo quy định pháp luật về căn cước hoặc hộ chiếu", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10.sp)),
          Row(
            children: [
              Text("số: ", style: TextStyle(fontSize: 10.sp)),
              Expanded(child: _buildTextField(_idNumberController)),
              SizedBox(width: 15.w),
              Text("cấp ngày: ", style: TextStyle(fontSize: 10.sp)),
              Expanded(child: _buildTextField(_idDateController)),
            ],
          ),
          _buildFormRow("tại: ", _idPlaceController),
          _buildFormRow("6. Địa chỉ thường trú: ", _addressController),
          _buildFormRow("7. Điện thoại liên hệ: ", _phoneController),
          Text("8. Trình độ chuyên môn:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10.sp)),
          Text("- Văn bằng, chứng chỉ đã được cấp: (tốt nghiệp trung học phổ thông trở lên)", style: TextStyle(fontSize: 10.sp)),
          _buildTextField(_qualificationController, maxLines: 2),
          
          SizedBox(height: 20.h),
          Text("Tôi xin đăng ký dự thi sát hạch để được cấp chứng chỉ hành nghề môi giới bất động sản.", style: TextStyle(fontSize: 10.sp)),
          
          SizedBox(height: 40.h),
          Align(
            alignment: Alignment.centerRight,
            child: Column(
              children: [
                Text("Người làm đơn", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10.sp)),
                Text("(Ký và ghi rõ họ tên)", style: TextStyle(fontStyle: FontStyle.italic, fontSize: 9.sp)),
                SizedBox(height: 50.h),
                Text(_hoTenController.text.isEmpty ? "Nhập họ tên" : _hoTenController.text, 
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10.sp, color: _hoTenController.text.isEmpty ? Colors.grey : Colors.black)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormRow(String label, TextEditingController controller, {bool isBold = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.bold, fontSize: 10.sp)),
          Expanded(child: _buildTextField(controller)),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(fontSize: 11.sp, color: Colors.black87),
      decoration: InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 2.h),
        enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.black12, width: 0.5)),
        focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF202244), width: 1)),
      ),
      onChanged: (val) => setState(() {}), // Refresh signature name
    );
  }

  Widget _buildBottomActions() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5)),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE1F0FF),
                  foregroundColor: const Color(0xFF1E3A8A),
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: 15.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                ),
                child: Text("Quay lại", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp)),
              ),
            ),
            SizedBox(width: 15.w),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _validateAndPrint,
                icon: const Icon(Icons.file_download_outlined, color: Colors.white),
                label: Text("In PDF", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E1E3A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: 15.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
