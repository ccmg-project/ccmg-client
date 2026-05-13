import 'package:client_app/logic/user/domain/entities/user_entity.dart';
import 'package:client_app/logic/auth/providers/auth_provider.dart';
import 'package:client_app/presentation/pages/main_screen/profile/edit_profile/edit_profile.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/presentation/pages/main_screen/profile/setting/setting.dart';
import 'package:client_app/presentation/pages/main_screen/profile/language/language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../intro/terms_condition_page.dart';
import 'helpcenter/helpcenter.dart';
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:client_app/logic/profile/providers/profile_provider.dart';
import '../../../molecules/profile/profile_menu_item.dart';
import 'package:client_app/logic/profile/providers/showcase_provider.dart';
import 'package:client_app/core/tokens/app_typography.dart';
import 'package:client_app/core/tokens/app_radius.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:client_app/core/localization/app_translation.dart';
import 'package:client_app/logic/localization/providers/locale_provider.dart';
import 'package:client_app/presentation/pages/main_screen/home/home_page.dart';
import 'package:client_app/presentation/pages/main_screen/main_screen.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final GlobalKey _updateProfileKey = GlobalKey();
  final GlobalKey _settingsKey = GlobalKey();
  final GlobalKey _helpKey = GlobalKey();
  bool _tourStarted = false;

  void _startTourIfNecessary(BuildContext context) {
    final shouldShowTour = ref.read(showcaseProvider);
    if (shouldShowTour && context.mounted) {
      ShowCaseWidget.of(context).startShowCase([_updateProfileKey, _settingsKey, _helpKey]);
      ref.read(showcaseProvider.notifier).completeTour();
    }
  }

  Widget _buildCustomTooltip(BuildContext context, String title, String description, int currentStep, int totalSteps) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        boxShadow: [
          BoxShadow(color: AppColor.gray300.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4))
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
                style: AppTypography.heading1.copyWith(fontSize: 18.sp)
              ),
              InkWell(
                onTap: () => ShowCaseWidget.of(context).dismiss(),
                child: Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: const BoxDecoration(color: AppColor.gray100, shape: BoxShape.circle),
                  child: Icon(Icons.close, color: AppColor.gray600, size: 18.sp),
                ),
              )
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            description, 
            style: AppTypography.bodyMd.copyWith(color: AppColor.gray700, height: 1.5)
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Bước $currentStep trên $totalSteps", style: AppTypography.bodySm.copyWith(color: AppColor.gray500)),
              Row(
                children: [
                  if (currentStep > 1)
                    OutlinedButton(
                      onPressed: () => ShowCaseWidget.of(context).previous(),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        minimumSize: Size(0, 36.h),
                        side: const BorderSide(color: AppColor.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm.r)),
                      ),
                      child: Text("Quay lại", style: AppTypography.bodySm.copyWith(color: AppColor.gray700)),
                    ),
                  if (currentStep > 1) SizedBox(width: 8.w),
                  ElevatedButton(
                    onPressed: () {
                      if (currentStep == totalSteps) {
                         ShowCaseWidget.of(context).dismiss();
                      } else {
                         ShowCaseWidget.of(context).next();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary, 
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      minimumSize: Size(0, 36.h),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm.r)),
                      elevation: 0,
                    ),
                    child: Text(
                      currentStep == totalSteps ? "Hoàn thành" : "Tiếp tục", 
                      style: AppTypography.bodySm.copyWith(color: Colors.white, fontWeight: FontWeight.bold)
                    ),
                  ),
                ],
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildShowcaseWrapper({
    required GlobalKey key,
    required String title,
    required String description,
    required int step,
    required int totalSteps,
    required Widget child,
  }) {
    return Builder(
      builder: (context) {
        return Showcase.withWidget(
          key: key,
          targetPadding: const EdgeInsets.all(4),
          targetShapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          container: _buildCustomTooltip(context, title, description, step, totalSteps),
          child: child,
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);

    return ShowCaseWidget(
      builder: (innerContext) {
        return VisibilityDetector(
          key: const Key('profile-page-visibility'),
          onVisibilityChanged: (info) {
            if (info.visibleFraction == 1.0 && !_tourStarted) {
              _tourStarted = true;
              Future.delayed(const Duration(milliseconds: 300), () {
                if (mounted) {
                  _startTourIfNecessary(innerContext);
                }
              });
            }
          },
          child: Scaffold(
            backgroundColor: AppColor.appBackground,
            appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
                ),
                centerTitle: true,
                title: Text(
                  'account'.tr(ref),
                  style: AppTypography.heading1.copyWith(
                    fontSize: 25.sp,
                    color: AppColor.textPrimary,
                  ),
                ),
            ),
            body: profileAsync.when(
              data: (user) {
                final userName = user.name;
                final initial = userName.isNotEmpty ? userName[0].toUpperCase() : 'U';

                return RefreshIndicator(
                  onRefresh: () => ref.refresh(userProfileProvider.future),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.only(bottom: 30.h),
                    child: Column(
                      children: [
                        SizedBox(height: 15.h),
                        Center(
                          child: Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            child: CircleAvatar(
                              radius: 70.r,
                              backgroundColor: AppColor.avatarCircleBackground,
                              child: Text(
                                  initial,
                                  style: AppTypography.heading1.copyWith(
                                    fontSize: 70.sp, 
                                    color: AppColor.textTertiary, 
                                  ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        Center(
                          child: Text(
                            userName,
                            style: AppTypography.heading2.copyWith(
                              fontSize: 22.sp,
                              color: AppColor.textPrimary,
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Center(
                          child: _buildShowcaseWrapper(
                            key: _updateProfileKey,
                            step: 1,
                            totalSteps: 3,
                            title: "Cập nhật hồ sơ",
                            description: "Nhấn vào đây để thay đổi thông tin cá nhân và ảnh đại diện của bạn.",
                            child: InkWell(
                              onTap: () {
                                AppNavigator.push(context, EditProfilePage(user: user));
                              },
                              borderRadius: BorderRadius.circular(30.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                                decoration: BoxDecoration(
                                  color: AppColor.gray200, 
                                  borderRadius: BorderRadius.circular(30.r),
                                ),
                                child: Text(
                                  'update_info'.tr(ref),
                                  style: AppTypography.buttonText.copyWith(
                                    fontSize: 16.sp,
                                    color: AppColor.gray900,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),
                        Column(
                          children: [
                            ProfileTile(
                              icon: Icons.public,
                              title: 'language'.tr(ref),
                              onTap: () {
                                AppNavigator.push(context, const LanguageSettingsPage());
                              },
                            ),
                            ProfileTile(
                              icon: Icons.description,
                              title: 'terms'.tr(ref),
                              onTap: () {
                                AppNavigator.push(context, const TermsConditionPage());
                              },
                            ),
                            _buildShowcaseWrapper(
                              key: _helpKey,
                              step: 3,
                              totalSteps: 3,
                              title: "customer_care".tr(ref),
                              description: "Nếu có bất kỳ thắc mắc nào, hãy liên hệ với đội ngũ CSKH để được giải đáp.",
                              child: ProfileTile(
                                icon: Icons.headset,
                                title: 'customer_care'.tr(ref),
                                onTap: () {
                                  AppNavigator.push(context, const HelpCenterPage());
                                },
                              ),
                            ),
                            ProfileTile(
                              icon: Icons.group, 
                              title: 'invite_friends'.tr(ref)
                            ),
                            ProfileTile(
                              icon: Icons.lightbulb_rounded, 
                              title: 'feedback'.tr(ref)
                            ),
                            ProfileTile(
                              icon: Icons.play_circle_filled_rounded, 
                              title: 'quick_guide'.tr(ref),
                              onTap: () {
                                // Điều hướng về Home (index 0) và kích hoạt tour
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(builder: (_) => const MainScreen(startTour: true)),
                                  (route) => false,
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Lỗi: $err'),
                    ElevatedButton(
                      onPressed: () => ref.refresh(userProfileProvider),
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }
    );
  }
}
