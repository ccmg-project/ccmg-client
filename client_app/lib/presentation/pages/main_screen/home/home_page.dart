import 'dart:async';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/controllers/user.controller.dart';
import 'package:client_app/presentation/atoms/assets/app_vectors.dart';
import 'package:client_app/presentation/pages/main_screen/exam/exam_page.dart';
import 'package:client_app/presentation/pages/main_screen/essay/essay_page.dart';
import 'package:client_app/presentation/pages/main_screen/menu_drawer/exam_history/all_exam_history.dart';
import 'package:client_app/presentation/pages/main_screen/profile/helpcenter/helpcenter.dart';
import 'package:client_app/presentation/pages/main_screen/comingsoon/coming_soon_page.dart';
import 'package:client_app/presentation/pages/main_screen/wrong_question/wrong_question_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
// import 'package:marquee/marquee.dart';
import 'dart:convert';
import 'package:showcaseview/showcaseview.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../../logic/models/promoitem.model.dart';

class HomePage extends StatefulWidget {
  final void Function()? onOpenDrawer;
  const HomePage({super.key, this.onOpenDrawer});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _displayName = '';
  bool _loading = true;

  final _userCtrl = UserController();

  int _currentBannerIndex = 0;
  List<dynamic> _allCoursesFromJson = [];
  List<dynamic> _displayedCourses = [];
  List<dynamic> _bannersFromJson = [];
  final List<String> _sources = ["GRESA", "TREBS"];
  int _selectedSourceIndex = 0;

  // --- SHOWCASE KEYS ---
  final GlobalKey _menuKey = GlobalKey();
  final GlobalKey _promoKey = GlobalKey();
  final GlobalKey _gridKey = GlobalKey();
  final GlobalKey _courseTitleKey = GlobalKey();

  bool _tourStarted = false;

  // Tính năng lướt lên top
  bool _showBackToTopButton = false;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(() {
      if (_scrollController.offset >= 200 && !_showBackToTopButton) {
        setState(() {
          _showBackToTopButton = true;
        });
      } else if (_scrollController.offset < 200 && _showBackToTopButton) {
        setState(() {
          _showBackToTopButton = false;
        });
      }
    });

    _taiDuLieu();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final prefs = await SharedPreferences.getInstance();
      bool hasSeen = prefs.getBool('tour_home_chuan_100') ?? false;

      if (!hasSeen && mounted) {
        ShowCaseWidget.of(context).startShowCase([
          _menuKey,
          _promoKey,
          _gridKey,
          _courseTitleKey
        ]);

        await prefs.setBool('tour_home_chuan_100', true);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _showDevelopmentDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true, // Cho phép đóng bằng cách nhấn ra ngoài
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r), // Bo góc giống như các thành phần khác
          ),
          backgroundColor: Colors.white,
          child: Container(
            padding: EdgeInsets.all(24.w), // Đệm xung quanh
            width: MediaQuery.of(context).size.width * 0.85, // Giới hạn chiều rộng
            child: Column(
              mainAxisSize: MainAxisSize.min, // Kích thước tối thiểu để vừa nội dung
              children: [
                // 1. Biểu tượng chuông
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2FE), // Màu nền xanh lam nhạt
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_active_outlined,
                    color: const Color(0xFF0284C7), // Màu biểu tượng chuông
                    size: 28.sp,
                  ),
                ),
                SizedBox(height: 20.h),

                // 2. Tiêu đề "Thông báo"
                Text(
                  "Thông báo",
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColor.textPrimary, // Sử dụng màu văn bản chính
                  ),
                ),
                SizedBox(height: 12.h),

                // 3. Nội dung thông báo
                Text(
                  "Tính năng này hiện đang trong quá trình phát triển và kiểm thử hệ thống. Vui lòng quay lại sau!",
                  textAlign: TextAlign.center, // Căn giữa văn bản
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColor.textSecondary, // Sử dụng màu văn bản phụ
                    height: 1.5, // Giãn dòng
                  ),
                ),
                SizedBox(height: 24.h),

                // 4. Nút "Tôi đã hiểu"
                SizedBox(
                  width: double.infinity, // Nút bấm toàn chiều rộng
                  height: 44.h, // Chiều cao nút
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(); // Đóng hộp thoại
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.buttonPrimary, // Sử dụng màu nút chính
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r), // Bo góc nhẹ cho nút
                      ),
                      elevation: 0, // Không đổ bóng
                    ),
                    child: Text(
                      "Tôi đã hiểu",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _taiDuLieu() async {
    setState(() => _loading = true);
    try {
      final name = await _userCtrl.getDisplayName();
      String jsonString = await rootBundle.loadString('assets/data/data.json');
      final jsonData = jsonDecode(jsonString);
      if (!mounted) return;
      setState(() {
        _displayName = (name ?? 'Người dùng').trim();
        if (jsonData is List) {
          _allCoursesFromJson = jsonData;
        } else if (jsonData is Map) {
          _allCoursesFromJson = jsonData['courses'] ?? jsonData['data'] ?? [];
          _bannersFromJson = jsonData['banners'] ?? [];
        }
        _filterCoursesBySource();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _filterCoursesBySource() {
    String currentSource = _sources[_selectedSourceIndex];
    setState(() {
      _displayedCourses = _allCoursesFromJson
          .where((course) => course['source'] == currentSource)
          .toList();
    });
  }

  // --- GIAO DIỆN HƯỚNG DẪN ĐÃ FIX LỖI "ĐƠ" KHI BẤM NEXT ---
  Widget _buildCustomTooltip(BuildContext showcaseCtx, GlobalKey currentKey, String title, String description, int currentStep, int totalSteps) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.85,
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))
            ]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp, color: const Color(0xFF1E293B))
                ),
                InkWell(
                  onTap: () => ShowCaseWidget.of(showcaseCtx).dismiss(),
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                    child: Icon(Icons.close, color: Colors.grey.shade600, size: 18.sp),
                  ),
                )
              ],
            ),
            SizedBox(height: 12.h),
            Text(
                description,
                style: TextStyle(color: Colors.grey.shade700, fontSize: 14.sp, height: 1.5)
            ),
            SizedBox(height: 20.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Bước $currentStep trên $totalSteps", style: TextStyle(color: Colors.grey.shade500, fontSize: 12.sp)),
                ElevatedButton(
                  onPressed: () {
                    // FIX CHÍNH LÀ Ở ĐÂY: Dùng completed(key) thay vì next()
                    if (currentStep == totalSteps) {
                      ShowCaseWidget.of(showcaseCtx).dismiss();
                    } else {
                      ShowCaseWidget.of(showcaseCtx).completed(currentKey);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    minimumSize: Size(0, 36.h),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                    elevation: 0,
                  ),
                  child: Text(
                      currentStep == totalSteps ? "Hoàn thành" : "Tiếp tục",
                      style: TextStyle(color: Colors.white, fontSize: 13.sp, fontWeight: FontWeight.bold)
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildShowcaseWrapper({
    required BuildContext showcaseCtx,
    required GlobalKey key,
    required String title,
    required String description,
    required int step,
    required Widget child,
    ShapeBorder shapeBorder = const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  }) {
    return Showcase.withWidget(
      key: key,
      targetShapeBorder: shapeBorder,
      targetPadding: const EdgeInsets.all(4),
      // TRUYỀN KEY VÀO ĐỂ NÚT BẤM BIẾT ĐƯỜNG MÀ NEXT
      container: _buildCustomTooltip(showcaseCtx, key, title, description, step, 4),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: ShowCaseWidget(
        builder: (innerContext) {

          // // --- ĐỢI ĐÚNG 3 GIÂY SAU KHI VÀO APP LÀ BUNG HƯỚNG DẪN ---
          // if (!_tourStarted) {
          //   _tourStarted = true;
          //   Future.delayed(const Duration(seconds: 3), () async {
          //     if (mounted) {
          //       final prefs = await SharedPreferences.getInstance();
          //       // Đổi key để test ngay lập tức
          //       bool hasSeen = prefs.getBool('tour_home_chuan_100') ?? false;
          //       if (!hasSeen) {
          //         ShowCaseWidget.of(innerContext).startShowCase([
          //           _menuKey, _promoKey, _gridKey, _courseTitleKey
          //         ]);
          //         await prefs.setBool('tour_home_chuan_100', true);
          //       }
          //     }
          //   });
          // }

          return Scaffold(
            backgroundColor: AppColor.appBackground,
            // Nút Scroll To Top
            floatingActionButton: AnimatedOpacity(
              opacity: _showBackToTopButton ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: FloatingActionButton(
                onPressed: _showBackToTopButton ? _scrollToTop : null,
                backgroundColor: AppColor.buttonPrimary, // Màu xanh chủ đạo
                elevation: 2,
                child: const Icon(Icons.arrow_upward, color: Colors.white),
              ),
            ),
            body: Column(
              children: [
                _buildHeader(innerContext),
                
                // DÍNH BẢNG TIN DƯỚI TOPBAR (Thoát khỏi SingleChildScrollView)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    children: [
                      SizedBox(height: 10.h),
                      _buildShowcaseWrapper(
                        showcaseCtx: innerContext,
                        key: _promoKey,
                        step: 2,
                        title: "Bảng tin nóng",
                        description: "Theo dõi các cập nhật mới nhất, lịch thi và ưu đãi dành riêng cho bạn tại đây.",
                        child: _buildPromotionBanner(),
                      ),
                      SizedBox(height: 10.h), // Thu nhỏ khoảng cách lại một chút
                    ],
                  ),
                ),

                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : RefreshIndicator(
                    onRefresh: _taiDuLieu,
                    child: SingleChildScrollView(
                      controller: _scrollController, // GẮN CONTROLLER
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          // Đã bỏ bảng tin ở đây
                          SizedBox(height: 10.h),
                          _buildMainFeatureSlider(),
                          SizedBox(height: 20.h),
                          _buildShowcaseWrapper(
                            showcaseCtx: innerContext,
                            key: _gridKey,
                            step: 3,
                            title: "Tính năng nổi bật",
                            description: "Truy cập nhanh vào hệ thống làm bài Trắc nghiệm, Tự luận, xem lại Câu sai và nhiều hơn thế.",
                            child: GridView.count(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              crossAxisCount: 3,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 1,
                              physics: const NeverScrollableScrollPhysics(),
                              children: [
                                _buildItem(
                                  icon: AppVector.iconExam,
                                  title: "Trắc nghiệm",
                                  iconColor: Colors.blue,
                                  bgColor: Colors.blue.withOpacity(0.2),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const ExamPage()),
                                  ),
                                ),
                                _buildItem(
                                  icon: AppVector.iconEssay,
                                  title: "Tự luận",
                                  iconColor: Colors.green,
                                  bgColor: Colors.green.withOpacity(0.2),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const EssayPage()),
                                  ),
                                ),
                                _buildItem(
                                  icon: AppVector.iconOclock,
                                  title: "Lịch sử",
                                  iconColor: Colors.orange,
                                  bgColor: Colors.orange.withOpacity(0.2),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const TotalHistoryPage()),
                                  ),
                                ),
                                _buildItem(
                                  icon: AppVector.iconHelp,
                                  title: "Hỗ trợ",
                                  iconColor: Colors.purple,
                                  bgColor: Colors.purple.withOpacity(0.2),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const HelpCenterPage()),
                                  ),
                                ),
                                _buildItem(
                                  icon: AppVector.iconWrong,
                                  title: "Câu sai",
                                  iconColor: Colors.red,
                                  bgColor: Colors.red.withOpacity(0.2),
                                  onTap: () => Navigator.push(
                                    context,
                                    // MaterialPageRoute(builder: (_) => const TotalHistoryPage()),
                                    MaterialPageRoute(builder: (_) => const WrongQuestionPage()),
                                  ),
                                ),
                                _buildItem(
                                  icon: AppVector.iconTag,
                                  title: "Đánh dấu",
                                  iconColor: Colors.blueGrey,
                                  bgColor: Colors.blueGrey.withOpacity(0.2),
                                  onTap: () => Navigator.push(
                                    context,
                                    // MaterialPageRoute(builder: (_) => const FlashcardPage()),
                                    MaterialPageRoute(builder: (_) => const ComingSoonPage()),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 20.h),
                          _buildShowcaseWrapper(
                            showcaseCtx: innerContext,
                            key: _courseTitleKey,
                            step: 4,
                            title: "Lộ trình học tập",
                            description: "Tiếp tục học các khóa học bạn đã đăng ký theo từng trung tâm.",
                            child: _buildSectionHeader(),
                          ),
                          SizedBox(height: 15.h),
                          _buildSourceTabs(),
                          SizedBox(height: 20.h),
                          _buildCourseCards(),
                          SizedBox(height: 30.h),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext showcaseCtx) {
    return Container(
      padding: EdgeInsets.only(
        top: 50.h,
        left: 15.w,
        right: 15.w,
        bottom: 20.h,
      ),
      decoration: const BoxDecoration(
        color: AppColor.priAppbar,
      ),
      child: Row(
        children: [
          _buildShowcaseWrapper(
            showcaseCtx: showcaseCtx,
            key: _menuKey,
            step: 1,
            title: "Menu mở rộng",
            description: "Khám phá thêm nhiều tính năng khác tại đây.",
            shapeBorder: const CircleBorder(),
            child: IconButton(
              icon: const Icon(Icons.menu, color: AppColor.textPrimary, size: 28),
              onPressed: widget.onOpenDrawer,
            ),
          ),
          SizedBox(width: 5.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chào, $_displayName',
                  style: TextStyle(
                    color: AppColor.textPrimary,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Bạn muốn học gì vào hôm nay? Hãy xem ở phía dưới',
                  style: TextStyle(
                    color: AppColor.textSecondary,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromotionBanner() {
    return Container(
      height: 38.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF2E9),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Icon(Icons.volume_up, color: AppColor.buttonWarning, size: 20.sp),
          SizedBox(width: 10.w),
          // SỬA: Đưa "Xem ngay" vào BÊN TRONG DraggablePromotionBanner
          Expanded(
            child: DraggablePromotionBanner(
              items: [
                PromotionItem(
                text: "Kỳ thi CCQG sắp diễn ra vào ngày 15/1. Đăng ký ngay để nhận ưu đãi hấp dẫn!",
                onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => const PromoWebViewBottomSheet(
                        url: 'https://soxaydung.hochiminhcity.gov.vn',
                        title: 'soxaydung.hochiminhcity...',
                      ),
                    );
                  },
                ),
                PromotionItem(
                  text: "Ủng hộ phát triển ứng dụng",
                  onTap: () {
                    // mở ảnh
                    showDialog(
                      context: context,
                      builder: (_) => Dialog(
                        child: Image.asset('assets/images/bankinfo.png'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ]
      ),
    );
  }

  Widget _buildMainFeatureSlider() {
    if (_bannersFromJson.isEmpty) {
      return SizedBox(height: 160.h);
    }
    return Stack(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            // height: 160.h,
            aspectRatio: 16 / 9,
            viewportFraction: 1.0,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            onPageChanged: (index, reason) {
              setState(() {
                _currentBannerIndex = index;
              });
            },
          ),
          items: _bannersFromJson.map((banner) {
            return Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColor.buttonPrimary,
                borderRadius: BorderRadius.circular(20.r),
                image: DecorationImage(
                  image: NetworkImage(banner['imageUrl'] ?? ''),
                  fit: BoxFit.cover,
                ),
              ),
            );
          }).toList(),
        ),
        Positioned(
          bottom: 10.h,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _bannersFromJson.asMap().entries.map((entry) {
              bool isSelected = _currentBannerIndex == entry.key;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isSelected ? 22.w : 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                    color: isSelected
                        ? AppColor.buttonPrimary
                        : Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      if(isSelected) BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)
                    ]
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildItem({
    required String icon,
    required String title,
    required Color iconColor,
    required Color bgColor,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColor.backgroundPrimary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SvgPicture.asset(
                icon,
                colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                width: 26,
                height: 26,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Khóa Học Của Tôi",
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColor.textPrimary,
          ),
        ),
        GestureDetector(
          onTap: () {},
          child: Row(
            children: [
              Text("Xem Thêm", style: TextStyle(color: AppColor.buttonWarning, fontSize: 13.sp)),
              const Icon(Icons.arrow_forward_ios, size: 14, color: AppColor.buttonWarning),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSourceTabs() {
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(_sources.length, (index) {
            bool isSelected = _selectedSourceIndex == index;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedSourceIndex = index;
                  _filterCoursesBySource();
                });
              },
              child: Container(
                margin: EdgeInsets.only(right: 12.w),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFD6E2ED) : Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : Colors.grey.withOpacity(0.2),
                  ),
                ),
                child: Text(
                  _sources[index],
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? const Color(0xFF2C3E50) : Colors.grey.shade600,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildCourseCards() {
    if (_displayedCourses.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: 20.h),
        child: const Center(child: Text("Không có dữ liệu cho mục này.")),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _displayedCourses.length,
      separatorBuilder: (_, __) => SizedBox(height: 20.h),
      itemBuilder: (context, index) {
        final course = _displayedCourses[index];
        return _buildSingleCourseCard(course);
      },
    );
  }

  Widget _buildSingleCourseCard(dynamic course) {
    return GestureDetector(
      onTap: () {
        // debugPrint("Tap vào khóa học: ${course['title']}");
        _showDevelopmentDialog(context);
      },
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          // height: 210.h,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            image: DecorationImage(
              image: NetworkImage(course['thumbnail'] ?? ''),
              fit: BoxFit.cover,
            ),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))
            ],
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.r),
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withOpacity(0.85),
                  Colors.black.withOpacity(0.4),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    course['source'].toString().toUpperCase(),
                    style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (course['category'] != null && course['category'].toString().isNotEmpty) ...[
                      Text(
                        course['category'].toString().toUpperCase(),
                        style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12.sp, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                      ),
                      SizedBox(height: 4.h),
                    ],
                    Text(
                      course['title'] ?? '',
                      style: TextStyle(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold, height: 1.3),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6.w,
                            runSpacing: 4.h,
                            children: [
                              Icon(Icons.location_on_outlined, color: Colors.white70, size: 14.sp),
                              Text(course['learningMode'] ?? 'Online', style: TextStyle(color: Colors.white, fontSize: 13.sp)),
                              _buildDotSeparator(),
                              Text(course['level'] ?? 'Cơ bản', style: TextStyle(color: Colors.white, fontSize: 13.sp)),
                              _buildDotSeparator(),
                              Text("bài học", style: TextStyle(color: Colors.white, fontSize: 13.sp)),
                              _buildDotSeparator(),
                              Text(course['language'] ?? 'Vietnamese', style: TextStyle(color: Colors.white, fontSize: 13.sp)),
                            ],
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 10.w),
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10.r)),
                          child: Text(
                            course['price'] ?? 'FREE',
                            style: TextStyle(color: Colors.white, fontSize: 15.sp, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDotSeparator() {
    return Container(
      width: 4.w,
      height: 4.w,
      decoration: const BoxDecoration(color: Colors.white60, shape: BoxShape.circle),
    );
  }
}

class DraggablePromotionBanner extends StatefulWidget {
  final List<PromotionItem> items;

  const DraggablePromotionBanner({
    super.key,
    required this.items,
  });

  @override
  State<DraggablePromotionBanner> createState() => _DraggablePromotionBannerState();
}

class _DraggablePromotionBannerState extends State<DraggablePromotionBanner> {
  final ScrollController _scrollController = ScrollController();
  bool _isInteracting = false;
  late final List<PromotionItem> _loopItems;

  @override
  void initState() {
    super.initState();
    _loopItems = [...widget.items, ...widget.items];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) _startAutoScroll();
      });
    });
  }

  Timer? _timer;
  bool _isPaused = false;
  int _loopCount = 0;

  void _startAutoScroll() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(milliseconds: 20), (timer) async {
      if (_isInteracting || !_scrollController.hasClients || _isPaused) return;

      final maxScroll = _scrollController.position.maxScrollExtent;
      final half = maxScroll / 2;
      final current = _scrollController.offset;

      // 👇 reset muộn hơn để kịp bấm
      if (current >= half + 80) {
        _scrollController.jumpTo(current - half);
        _loopCount++;

        if (_loopCount >= 2) {
          _isPaused = true;
          _loopCount = 0;

          await Future.delayed(const Duration(milliseconds: 1500));

          _isPaused = false;
        }
      } else {
        _scrollController.jumpTo(current + 0.5);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) {
        _isInteracting = true;
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.offset);
        }
      },
      onPointerUp: (_) {
        _isInteracting = false;
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (!_isInteracting && mounted) {
            _startAutoScroll();
          }
        });
      },
      onPointerCancel: (_) {
        _isInteracting = false;
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!_isInteracting && mounted) {
            _startAutoScroll();
          }
        });
      },
      child: GestureDetector(
        // THÊM: Bắt sự kiện tap vào toàn bộ vùng text đang chạy
        child: ListView.builder(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: _loopItems.length,
          itemBuilder: (context, index) {
            final item = _loopItems[index];

            return Container(
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.only(right: 40.w), // khoảng cách giữa 2 block
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.text,
                    style: TextStyle(
                      color: AppColor.textPrimary,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 8.w),

                  GestureDetector(
                    onTap: item.onTap,
                    child: Text(
                      "Xem ngay",
                      style: TextStyle(
                        color: AppColor.buttonWarning,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class PromoWebViewBottomSheet extends StatefulWidget {
  final String url;
  final String title;

  const PromoWebViewBottomSheet({super.key, required this.url, required this.title});

  @override
  State<PromoWebViewBottomSheet> createState() => _PromoWebViewBottomSheetState();
}

class _PromoWebViewBottomSheetState extends State<PromoWebViewBottomSheet> {
  late final WebViewController _controller;
  double _progress = 0; // Thêm biến để làm thanh tiến trình tải trang (màu xanh)

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            if (mounted) {
              setState(() => _progress = progress / 100);
            }
          },
          onPageFinished: (String url) {
            if (mounted) {
              setState(() => _progress = 1.0);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    // Lấy chiều cao màn hình để Bottom Sheet chiếm 90% (chừa lại một chút ở trên)
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.9,
      decoration: const BoxDecoration(
        color: Color(0xFF2C2C2C), // Màu xám đen giống trong ảnh của bạn
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // 1. Phần Header (Thanh kéo, Tiêu đề, Nút Đóng)
          Padding(
            padding: EdgeInsets.only(top: 10.h, bottom: 12.h, left: 16.w, right: 16.w),
            child: Column(
              children: [
                // Thanh gạch ngang (Drag handle)
                Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade600,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                SizedBox(height: 16.h),
                // Hàng chứa Tiêu đề và Nút đóng
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(width: 40.w), // Tạo khoảng trống để đẩy Title ra giữa
                    Expanded(
                      child: Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context), // Tắt Bottom sheet
                      child: Text(
                        "Đóng",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 2. Thanh tiến trình tải trang (Giống trình duyệt thật)
          if (_progress < 1.0)
            LinearProgressIndicator(
              value: _progress,
              backgroundColor: Colors.transparent,
              color: Colors.blue, // Màu thanh tải
              minHeight: 2,
            )
          else
            const SizedBox(height: 2), // Chiếm chỗ để layout không bị giật khi tải xong

          // 3. Khung hiển thị Web
          Expanded(
            child: Container(
              color: Colors.white, // Phải có nền trắng cho phần web
              child: WebViewWidget(controller: _controller),
            ),
          ),
        ],
      ),
    );
  }
}