import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/core/tokens/app_typography.dart';
import 'package:client_app/logic/essay/providers/essay_provider.dart';
import 'package:client_app/presentation/atoms/assets/app_vectors.dart';
import 'package:client_app/presentation/molecules/app_searchbar.dart';
import 'package:client_app/presentation/molecules/essay/essay_card.dart';
import 'package:client_app/presentation/organisms/essay/essay_filter_tabs.dart';
import 'package:client_app/core/localization/app_translation.dart';

class EssayPage extends ConsumerStatefulWidget {
  const EssayPage({super.key});

  @override
  ConsumerState<EssayPage> createState() => _EssayPageState();
}

class _EssayPageState extends ConsumerState<EssayPage> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(essayProvider);
    final notifier = ref.read(essayProvider.notifier);

    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        title: Text(
          "essay_title".tr(ref),
          style: AppTypography.heading3.copyWith(
            color: AppColor.textpriCol,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: AppColor.priAppbar,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(115.h),
          child: Material(
            color: AppColor.priAppbar,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  child: AppSearchBar(
                    value: state.searchQuery,
                    placeholder: "search_hint".tr(ref),
                    onChange: (val) {
                      notifier.applySearch(val);
                    },
                    fillColor: AppColor.gray100,
                    borderRadius: 12.r,
                    border: Border.all(color: Colors.transparent),
                    padding: EdgeInsets.zero,
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(left: 12.w, right: 8.w),
                      child: SvgPicture.asset(
                        AppVector.iconSearch,
                        width: 18.w,
                        height: 18.w,
                        colorFilter: const ColorFilter.mode(
                          AppColor.textSecondary,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    suffixIcon: state.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: AppColor.gray500),
                            onPressed: () {
                              notifier.applySearch("");
                              FocusScope.of(context).unfocus();
                            },
                          )
                        : null,
                  ),
                ),
                EssayFilterTabs(),
              ],
            ),
          ),
        ),
      ),
      body: state.isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColor.buttonprimaryCol,
              ),
            )
          : state.filteredList.isEmpty
              ? _buildEmptyState()
              : ListView.separated(
                  padding: EdgeInsets.all(16.w),
                  itemCount: state.filteredList.length,
                  separatorBuilder: (context, index) => SizedBox(height: 14.h),
                  itemBuilder: (context, index) {
                    return EssayCard(
                      index: index,
                    );
                  },
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.find_in_page_outlined,
            size: 70.r,
            color: AppColor.gray300,
          ),
          SizedBox(height: 16.h),
          Text(
            "Không tìm thấy nội dung phù hợp",
            style: AppTypography.bodyMd.copyWith(color: AppColor.gray500),
          ),
        ],
      ),
    );
  }
}
