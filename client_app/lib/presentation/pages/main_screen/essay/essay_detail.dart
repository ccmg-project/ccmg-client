import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/essay/domain/entities/essay_entity.dart';
import 'package:client_app/logic/essay/providers/essay_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/localization/app_translation.dart';
import 'package:client_app/core/tokens/app_typography.dart';

import 'essay_list.dart';

class EssayDetailPage extends ConsumerStatefulWidget {
  final int initialIndex;

  const EssayDetailPage({
    super.key, 
    required this.initialIndex,
  });

  @override
  ConsumerState<EssayDetailPage> createState() => _EssayDetailPageState();
}

class _EssayDetailPageState extends ConsumerState<EssayDetailPage> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showEssayBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // Để lộ bo góc nếu muốn
      builder: (context) => const EssayListSheet(),
    ).then((selectedIndex) {
      // Nếu bạn muốn trả về index từ BottomSheet để nhảy trang
      if (selectedIndex != null && selectedIndex is int) {
        _pageController.animateToPage(
          selectedIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final essayState = ref.watch(essayProvider);
    final essayList = essayState.filteredList;
    
    if (essayList.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("Lỗi")),
        body: const Center(child: Text("Không có dữ liệu bài luận")),
      );
    }
    
    // Đảm bảo index không bị out of range nếu list bị thay đổi
    final safeIndex = _currentIndex >= essayList.length ? essayList.length - 1 : _currentIndex;

    String tagName = essayState.currentCategory == EssayCategory.professional 
        ? "professional".tr(ref).toUpperCase() 
        : "basic".tr(ref).toUpperCase();

    return Scaffold(
      backgroundColor: AppColor.gray100, // Nền xám nhạt
      appBar: AppBar(
        backgroundColor: AppColor.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColor.gray800),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              "essay_detail_title".tr(ref),
              style: AppTypography.heading4.copyWith(
                color: AppColor.gray800,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              "${"question_label".tr(ref)} ${safeIndex + 1} / ${essayList.length}",
              style: AppTypography.bodySm.copyWith(
                color: AppColor.gray400,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      // --- NỘI DUNG VUỐT TRÁI PHẢI ---
      body: PageView.builder(
        controller: _pageController,
        itemCount: essayList.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final essay = essayList[index];
          return _buildEssayContent(essay, tagName);
        },
      ),
      // --- THANH ĐIỀU HƯỚNG PREV / NEXT BÊN DƯỚI ---
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        decoration: const BoxDecoration(
          color: AppColor.surface,
          border: Border(top: BorderSide(color: AppColor.gray200)),
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _navBtn(
                "prev".tr(ref), 
                Icons.arrow_back_ios_new_rounded, 
                _currentIndex > 0 ? () {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300), 
                    curve: Curves.easeInOut,
                  );
                } : null,
              ),

              _circleNavButton(
                Icons.format_list_bulleted_rounded, // Hoặc Icons.layers_outlined
                    () => _showEssayBottomSheet(context),
              ),

              _navBtn(
                "next".tr(ref), 
                Icons.arrow_forward_ios_rounded, 
                safeIndex < essayList.length - 1 ? () {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300), 
                    curve: Curves.easeInOut,
                  );
                } : null, 
                isNext: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circleNavButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46, height: 46,
        decoration: BoxDecoration(
          color: AppColor.examCircleBlueGray,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColor.gray800, size: 24),
      ),
    );
  }

  // --- HÀM VẼ NÚT PREV / NEXT Y HỆT BÊN EXAM PAGE ---
  Widget _navBtn(String txt, IconData ic, VoidCallback? fn, {bool isNext = false}) {
    bool isActive = fn != null;
    return InkWell(
      onTap: fn,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isActive ? AppColor.examCircleBlueGray : AppColor.gray100, // Nền xanh lơ nhạt
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            if (!isNext) Icon(ic, color: isActive ? AppColor.gray800 : AppColor.gray400, size: 16.sp),
            if (!isNext) SizedBox(width: 6.w),
            Text(
              txt, 
              style: AppTypography.bodyMd.copyWith(
                color: isActive ? AppColor.gray800 : AppColor.gray400, 
                fontWeight: FontWeight.bold, 
              ),
            ),
            if (isNext) SizedBox(width: 6.w),
            if (isNext) Icon(ic, color: isActive ? AppColor.gray800 : AppColor.gray400, size: 16.sp),
          ],
        ),
      ),
    );
  }

  // --- HÀM VẼ NỘI DUNG TỪNG TRANG ---
  Widget _buildEssayContent(EssayPrompt essay, String tagName) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. THẺ CÂU HỎI
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: AppColor.surface,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.gray900.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: essay.category == EssayCategory.basic 
                            ? AppColor.categoryBasicBackground 
                            : AppColor.categoryProfessionalBackground,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: essay.category == EssayCategory.basic 
                              ? AppColor.categoryBasicBorder 
                              : AppColor.categoryProfessionalBorder,
                        ),
                      ),
                      child: Text(
                        essay.category == EssayCategory.basic ? "basic".tr(ref).toUpperCase() : "professional".tr(ref).toUpperCase(),
                        style: AppTypography.bodySm.copyWith(
                          color: essay.category == EssayCategory.basic 
                              ? AppColor.categoryBasicText 
                              : AppColor.categoryProfessionalText,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      essay.content,
                      style: AppTypography.heading4.copyWith(
                        color: AppColor.gray800,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 20.h),

              // 2. THẺ GỢI Ý (THEO HÌNH MẪU)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: AppColor.surface,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColor.gray900.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.lightbulb_outline, color: AppColor.brandStar, size: 24),
                        SizedBox(width: 12.w),
                        Text(
                          "hint_label".tr(ref),
                          style: AppTypography.heading4.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColor.gray800,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    ...essay.keywords.map((key) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 16.h),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: EdgeInsets.only(top: 6.h),
                              width: 8.w,
                              height: 8.w,
                              decoration: const BoxDecoration(
                                color: AppColor.gray400,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Text(
                                key,
                                style: AppTypography.bodyMd.copyWith(
                                  color: AppColor.gray600,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
              
              SizedBox(height: 100.h), // Khoảng trống cho con bot phía dưới
            ],
          ),
        ),
      ],
    );
  }
}
