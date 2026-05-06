import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import 'package:client_app/core/tokens/app_color.dart';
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
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(essayProvider.notifier).setCategory("CO_SO");
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(essayProvider);
    final notifier = ref.read(essayProvider.notifier);

    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        title: Text(
          "essay_title".tr(ref),
          style: TextStyle(
            color: AppColor.textpriCol,
            fontWeight: FontWeight.bold,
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
                    value: _searchController.text,
                    placeholder: "search_hint".tr(ref),
                    onChange: (val) {
                      setState(() {
                        _searchController.text = val;
                      });
                      notifier.applySearch(val);
                    },
                    fillColor: Colors.grey[100],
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
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                              });
                              notifier.applySearch("");
                              FocusScope.of(context).unfocus();
                            },
                          )
                        : null,
                  ),
                ),
                EssayFilterTabs(searchController: _searchController),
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
                      list: state.filteredList,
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
            color: Colors.grey[300],
          ),
          SizedBox(height: 16.h),
          Text(
            "Không tìm thấy nội dung phù hợp",
            style: TextStyle(color: Colors.grey, fontSize: 14.sp),
          ),
        ],
      ),
    );
  }
}
