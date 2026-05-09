import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../logic/bookmark/providers/bookmark_provider.dart';
import '../../../../core/tokens/app_color.dart';
import '../../../../core/tokens/app_typography.dart';
import '../../../../logic/dictionary/domain/entities/dictionary_entity.dart';
import '../../../../logic/dictionary/providers/dictionary_provider.dart';
import '../../../../widget/modal/show_modal.dart';
import '../../../../widget/smarttext.dart';
import '../../../molecules/exam/answer_option_button.dart';

class BookmarkQuestionReviewPage extends ConsumerStatefulWidget {
  const BookmarkQuestionReviewPage({super.key});

  @override
  ConsumerState<BookmarkQuestionReviewPage> createState() => _BookmarkQuestionReviewPageState();
}

class _BookmarkQuestionReviewPageState extends ConsumerState<BookmarkQuestionReviewPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  int? _selectedOptionIndex;
  bool _isAnswerChecked = false;
  final Set<String> _removedBookmarks = {};

  void _handleOptionSelected(int optIdx) {
    if (_isAnswerChecked) return;

    setState(() {
      _selectedOptionIndex = optIdx;
      _isAnswerChecked = true;
    });
  }

  void _nextQuestion(int totalQuestions) {
    if (_currentIndex < totalQuestions - 1) {
      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      ref.invalidate(getMyBookmarksProvider);
      Navigator.pop(context); // Hoàn thành
    }
  }

  @override
  Widget build(BuildContext context) {
    final questionsAsync = ref.watch(getMyBookmarksProvider);
    final dictAsync = ref.watch(dictionaryListProvider);
    final List<DictionaryEntity> dictionary = dictAsync.value ?? [];

    return questionsAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) => Scaffold(body: Center(child: Text('Lỗi: $err'))),
      data: (questions) {
        if (questions.isEmpty) {
          return const Scaffold(body: Center(child: Text('Không có câu hỏi đánh dấu nào!')));
        }

        return Scaffold(
          backgroundColor: AppColor.appBackground,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              children: [
                Text("Câu Đánh Dấu", style: AppTypography.heading4.copyWith(fontSize: 18.sp, color: AppColor.textPrimary)),
                Text("CÂU HỎI ${_currentIndex + 1}/${questions.length}", style: AppTypography.caption.copyWith(fontSize: 12.sp, color: AppColor.textSecondary)),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(2.0),
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / questions.length,
                backgroundColor: AppColor.border,
                color: AppColor.buttonPrimary,
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(), // Cấm vuốt tay, bắt bấm nút
                  onPageChanged: (idx) => setState(() {
                    _currentIndex = idx;
                    _selectedOptionIndex = null;
                    _isAnswerChecked = false;
                  }),
                  itemCount: questions.length,
                  itemBuilder: (context, index) {
                    final q = questions[index];
                    return SingleChildScrollView(
                      padding: EdgeInsets.all(20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                                decoration: BoxDecoration(
                                  color: AppColor.priAppbar,
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  "Câu ${_currentIndex + 1}",
                                  style: AppTypography.bodyMd.copyWith(color: AppColor.textDrawer, fontWeight: FontWeight.bold),
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  _removedBookmarks.contains(q.id) ? Icons.bookmark_border : Icons.bookmark, 
                                  color: AppColor.buttonPrimary
                                ),
                                onPressed: () async {
                                  final isRemoved = _removedBookmarks.contains(q.id);
                                  final success = await ref.read(bookmarkActionNotifierProvider.notifier).toggleBookmark(q.id, !isRemoved);
                                  if (success) {
                                    setState(() {
                                      if (isRemoved) {
                                        _removedBookmarks.remove(q.id);
                                      } else {
                                        _removedBookmarks.add(q.id);
                                      }
                                    });
                                  }
                                },
                              )
                            ],
                          ),
                          SizedBox(height: 16.h),
                          SmartText(
                            text: q.content,
                            dictionary: dictionary,
                            onTermTap: (term) => showTermDetailModal(context, term),
                            style: AppTypography.bodyMd.copyWith(
                              fontSize: 16.sp,
                              height: 1.5,
                              color: AppColor.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 24.h),
                          
                          // Danh sách đáp án dùng AnswerOptionButton
                          ...List.generate(q.answers.length, (optIdx) {
                            final String label = String.fromCharCode(65 + optIdx);
                            final isCorrect = (optIdx == q.correctIndex);
                            final isSelected = (_selectedOptionIndex == optIdx);
                            
                            AnswerStatus status = AnswerStatus.unselected;
                            
                            if (_isAnswerChecked) {
                              if (isCorrect) {
                                status = AnswerStatus.correct;
                              } else if (isSelected) {
                                status = AnswerStatus.wrong;
                              }
                            } else if (isSelected) {
                              status = AnswerStatus.selected; 
                            }

                            return AnswerOptionButton(
                              label: label,
                              content: q.answers[optIdx],
                              status: status,
                              dictionary: dictionary,
                              onTermTap: (term) => showTermDetailModal(context, term),
                              onTap: () => _handleOptionSelected(optIdx),
                            );
                          }),

                          // Hiển thị giải thích
                          if (_isAnswerChecked && q.explanation != null && q.explanation!.isNotEmpty) ...[
                            SizedBox(height: 20.h),
                            Container(
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: AppColor.examExplanationBg,
                                border: Border.all(color: AppColor.examExplanationBorder),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.lightbulb_outline, color: AppColor.examExplanationBorder, size: 20.sp),
                                      SizedBox(width: 8.w),
                                      Text(
                                        "Giải thích chi tiết",
                                        style: AppTypography.bodyMd.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColor.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8.h),
                                  SmartText(
                                    text: q.explanation!,
                                    dictionary: dictionary,
                                    onTermTap: (term) => showTermDetailModal(context, term),
                                    style: AppTypography.bodyMd.copyWith(
                                      color: AppColor.textPrimary,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
              
              // Nút tiếp tục (chỉ hiện khi đã kiểm tra)
              if (_isAnswerChecked)
                Padding(
                  padding: EdgeInsets.all(20.w),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56.h,
                    child: ElevatedButton(
                      onPressed: () => _nextQuestion(questions.length),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.buttonPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                      ),
                      child: Text(
                        _currentIndex < questions.length - 1 ? "Câu tiếp theo" : "Hoàn thành",
                        style: AppTypography.buttonText.copyWith(color: Colors.white, fontSize: 16.sp),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    ref.invalidate(getMyBookmarksProvider);
    super.dispose();
  }
}
