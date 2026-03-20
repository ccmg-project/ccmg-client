import 'package:client_app/config/assets/app_vectors.dart';
import 'package:client_app/controllers/essay.controller.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/controllers/essay.controller.dart';
import 'package:client_app/logic/models/essay.model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'essay_detail.dart';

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
      ref.read(essayProvider.notifier).loadGroup("Kiến thức cơ sở");
    });
  }

  @override
  void dispose() {
    _searchController.dispose(); // 🔥 fix leak
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(essayProvider);
    final notifier = ref.read(essayProvider.notifier);

    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        title: const Text(
          "Ôn thi Tự luận",
          style: TextStyle(
            color: AppColor.textpriCol,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColor.white,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(115.h),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    setState(() {}); // 🔥 để update icon clear
                    notifier.applySearch(val);
                  },
                  style: const TextStyle(color: AppColor.textpriCol),
                  decoration: InputDecoration(
                    hintText: "Tìm danh mục hoặc nội dung...",
                    hintStyle: TextStyle(
                      color: Colors.grey,
                      fontSize: 14.sp,
                    ),
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(left: 12.w, right: 8.w),
                      child: SvgPicture.asset(
                        AppVector.iconSearch,
                        width: 18.w,
                        height: 18.w,
                        colorFilter: const ColorFilter.mode(
                          AppColor.textSecondCol,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    prefixIconConstraints: BoxConstraints(
                      minHeight: 36.h,
                      minWidth: 36.w,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              _searchController.clear();
                              notifier.applySearch("");
                              setState(() {});
                              FocusScope.of(context).unfocus();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.grey[100],
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 0,
                      horizontal: 16.w,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              /// TAB
              Row(
                children: [
                  _tabButton("Kiến thức cơ sở", state.currentGroup),
                  _tabButton("Kiến thức chuyên môn", state.currentGroup),
                ],
              ),
            ],
          ),
        ),
      ),

      /// BODY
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
                  separatorBuilder: (_, __) => SizedBox(height: 14.h),
                  itemBuilder: (context, index) {
                    final EssayModel item = state.filteredList[index];
                    return _buildEssayCard(item, index + 1);
                  },
                ),
    );
  }

  Widget _buildEssayCard(EssayModel item, int displayIndex) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15.r),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EssayDetailPage(essay: item),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.buttonprimaryCol.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text(
                      "Câu $displayIndex",
                      style: TextStyle(
                        color: AppColor.buttonprimaryCol,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      item.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColor.textpriCol.withOpacity(0.7),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Text(
                item.content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: AppColor.textpriCol,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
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
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(String group, String currentGroup) {
    bool isSelected = currentGroup == group;

    return Expanded(
      child: InkWell(
        onTap: () {
          ref.read(essayProvider.notifier).loadGroup(group);
          _searchController.clear();
          setState(() {});
        },
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(vertical: 14.h),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected
                    ? AppColor.buttonprimaryCol
                    : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            group,
            style: TextStyle(
              color: isSelected
                  ? AppColor.buttonprimaryCol
                  : Colors.grey,
              fontWeight:
                  isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 14.sp,
            ),
          ),
        ),
      ),
    );
  }
}