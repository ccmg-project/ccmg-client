import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/essay/domain/entities/essay_entity.dart';
import 'package:client_app/logic/essay/providers/essay_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/core/localization/app_translation.dart';

import 'essay_list.dart';

class EssayDetailPage extends ConsumerStatefulWidget {
  final List<EssayPrompt> essayList; 
  final int initialIndex;

  const EssayDetailPage({
    super.key, 
    required this.essayList, 
    required this.initialIndex,
  });

  @override
  ConsumerState<EssayDetailPage> createState() => _EssayDetailPageState();
}

class _EssayDetailPageState extends ConsumerState<EssayDetailPage> {
  late PageController _pageController;
  late int _currentIndex;
  static const Color circleBlueGray = Color(0xFFD0DEE8); // Màu xanh lơ nhạt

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
    String tagName = essayState.currentCategory == "CHUYEN_MON" 
        ? "professional".tr(ref).toUpperCase() 
        : "basic".tr(ref).toUpperCase();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Nền xám nhạt
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              "essay_detail_title".tr(ref),
              style: TextStyle(
                color: const Color(0xFF1E293B),
                fontWeight: FontWeight.w800,
                fontSize: 18.sp,
              ),
            ),
            Text(
              "${"question_label".tr(ref)} ${_currentIndex + 1} / ${widget.essayList.length}",
              style: TextStyle(
                color: const Color(0xFF94A3B8),
                fontWeight: FontWeight.w600,
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      ),
      // --- NỘI DUNG VUỐT TRÁI PHẢI ---
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.essayList.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final essay = widget.essayList[index];
          return _buildEssayContent(essay, tagName);
        },
      ),
      // --- THANH ĐIỀU HƯỚNG PREV / NEXT BÊN DƯỚI ---
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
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
                _currentIndex < widget.essayList.length - 1 ? () {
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
          color: circleBlueGray,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xFF1E293B), size: 24),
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
          color: isActive ? const Color(0xFFD0DEE8) : Colors.grey.shade100, // Nền xanh lơ nhạt
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            if (!isNext) Icon(ic, color: isActive ? const Color(0xFF1E293B) : Colors.grey.shade400, size: 16.sp),
            if (!isNext) SizedBox(width: 6.w),
            Text(
              txt, 
              style: TextStyle(
                color: isActive ? const Color(0xFF1E293B) : Colors.grey.shade400, 
                fontWeight: FontWeight.bold, 
                fontSize: 15.sp,
              ),
            ),
            if (isNext) SizedBox(width: 6.w),
            if (isNext) Icon(ic, color: isActive ? const Color(0xFF1E293B) : Colors.grey.shade400, size: 16.sp),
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
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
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
                        color: essay.category == "CO_SO" 
                            ? const Color(0xFFE0F2FE) 
                            : const Color(0xFFF5E6FF),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: essay.category == "CO_SO" 
                              ? const Color(0xFF0369A1).withOpacity(0.2) 
                              : const Color(0xFF9333EA).withOpacity(0.2),
                        ),
                      ),
                      child: Text(
                        essay.category == "CO_SO" ? "basic".tr(ref).toUpperCase() : "professional".tr(ref).toUpperCase(),
                        style: TextStyle(
                          color: essay.category == "CO_SO" 
                              ? const Color(0xFF0369A1) 
                              : const Color(0xFF9333EA),
                          fontWeight: FontWeight.w800,
                          fontSize: 12.sp,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      essay.content,
                      style: TextStyle(
                        fontSize: 17.sp,
                        color: const Color(0xFF1E293B),
                        fontWeight: FontWeight.w700,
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
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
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
                        const Icon(Icons.lightbulb_outline, color: Color(0xFFFACC15), size: 24),
                        SizedBox(width: 12.w),
                        Text(
                          "hint_label".tr(ref),
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1E293B),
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
                                color: Color(0xFF94A3B8),
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Text(
                                key,
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  color: const Color(0xFF475569),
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
