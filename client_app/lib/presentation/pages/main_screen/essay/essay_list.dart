import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/tokens/app_color.dart';
import '../../../../core/tokens/app_radius.dart';
import '../../../../core/tokens/app_typography.dart';
import '../../../../logic/essay/providers/essay_provider.dart';
import '../../../../logic/essay/essay_entity.dart';

class EssayListSheet extends ConsumerWidget {
  const EssayListSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final essayState = ref.watch(essayProvider);
    final controller = ref.read(essayProvider.notifier);

    return Container(
      decoration: const BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar trên đầu sheet
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: AppColor.gray300,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Text(
                  "Danh sách: ${essayState.currentGroup}",
                  style: AppTypography.heading1, // Dùng Typography chuẩn
                ),
                const SizedBox(height: 16),

                // Ô tìm kiếm theo phong cách App
                TextField(
                  style: AppTypography.bodyMd,
                  decoration: InputDecoration(
                    hintText: "Tìm kiếm nội dung hoặc từ khóa...",
                    hintStyle: AppTypography.caption.copyWith(color: AppColor.textMuted),
                    prefixIcon: const Icon(Icons.search, size: 20, color: AppColor.gray500),
                    filled: true,
                    fillColor: AppColor.gray100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (value) => controller.applySearch(value),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),
          const Divider(color: AppColor.divider, height: 1),

          Expanded(
            child: essayState.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColor.brandPrimary))
                : essayState.filteredList.isEmpty
                ? const Center(child: Text("Không tìm thấy bài viết nào"))
                : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: essayState.filteredList.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final EssayPrompt item = essayState.filteredList[index];
                return InkWell(
                  onTap: () => Navigator.pop(context, index),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColor.backgroundSecondary,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColor.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${index + 1}.",
                              style: AppTypography.bodyLg.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColor.brandPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item.content,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodyLg,
                              ),
                            ),
                            if (item.isVerified)
                              const Icon(Icons.verified,
                                  color: AppColor.primaryBlue, size: 18),
                          ],
                        ),
                        if (item.keywords.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: item.keywords.map((k) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColor.cardNumberBackground,
                                borderRadius: BorderRadius.circular(AppRadius.sm),
                              ),
                              child: Text(
                                k,
                                style: AppTypography.caption.copyWith(
                                  color: AppColor.cardNumberText,
                                  fontSize: 10,
                                ),
                              ),
                            )).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}