import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../logic/wrong_question/providers/wrong_question_provider.dart';
import '../../../../core/tokens/app_color.dart';

class WrongQuestionReviewPage extends ConsumerStatefulWidget {
  const WrongQuestionReviewPage({super.key});

  @override
  ConsumerState<WrongQuestionReviewPage> createState() => _WrongQuestionReviewPageState();
}

class _WrongQuestionReviewPageState extends ConsumerState<WrongQuestionReviewPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  int? _selectedOptionIndex;
  bool _isAnswerChecked = false;

  @override
  Widget build(BuildContext context) {
    final questionsAsync = ref.watch(getAllWrongQuestionsProvider);

    return questionsAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) => Scaffold(body: Center(child: Text('Lỗi: $err'))),
      data: (questions) {
        if (questions.isEmpty) {
          return const Scaffold(body: Center(child: Text('Không có câu hỏi sai nào!')));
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
                Text("Luyện Câu Sai", style: TextStyle(color: AppColor.textPrimary, fontWeight: FontWeight.bold, fontSize: 18.sp)),
                Text("CÂU HỎI ${_currentIndex + 1}/${questions.length}", style: TextStyle(color: AppColor.textSecondary, fontSize: 12.sp)),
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
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Câu hỏi ${_currentIndex + 1}:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp, color: AppColor.textPrimary)),
                          SizedBox(height: 12.h),
                          // Card Câu hỏi
                          Container(
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(q.content, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, height: 1.4, color: AppColor.textPrimary)),
                                SizedBox(height: 16.h),
                                if (_isAnswerChecked && q.explanation != null && q.explanation!.isNotEmpty)
                                  Container(
                                    padding: EdgeInsets.all(12.w),
                                    decoration: BoxDecoration(
                                      color: AppColor.examExplanationBg,
                                      border: Border.all(color: AppColor.examExplanationBorder),
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    child: Text(
                                      "Giải thích: ${q.explanation}",
                                      style: TextStyle(color: AppColor.textPrimary, fontSize: 14.sp),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          SizedBox(height: 20.h),
                          // Danh sách đáp án
                          ...List.generate(q.options.length, (optIdx) {
                            final isCorrect = (optIdx == q.correctOptionIndex);
                            final isSelected = (_selectedOptionIndex == optIdx);
                            final isChosenWrong = (_isAnswerChecked && isSelected && !isCorrect);
                            final shouldShowCorrect = (_isAnswerChecked && isCorrect);

                            Color bgColor = AppColor.backgroundPrimary;
                            Color borderColor = AppColor.border;
                            Color textColor = AppColor.textPrimary;
                            Widget prefixIcon = _buildAlphaIcon(optIdx, isSelected);

                            if (shouldShowCorrect) {
                              bgColor = AppColor.reviewCorrectBg;
                              borderColor = AppColor.examCorrectFill;
                              textColor = AppColor.reviewCorrectText;
                              prefixIcon = _buildStatusIcon(Icons.check, AppColor.examCorrectFill);
                            } else if (isChosenWrong) {
                              bgColor = AppColor.reviewIncorrectBg;
                              borderColor = AppColor.examWrongFill;
                              textColor = AppColor.reviewIncorrectText;
                              prefixIcon = _buildStatusIcon(Icons.close, AppColor.examWrongFill);
                            } else if (isSelected && !_isAnswerChecked) {
                              bgColor = AppColor.answerSelectedBackground;
                              borderColor = AppColor.answerSelectedBorder;
                              textColor = AppColor.answerSelectedText;
                              prefixIcon = _buildAlphaIcon(optIdx, true);
                            }

                            return GestureDetector(
                              onTap: _isAnswerChecked ? null : () {
                                setState(() {
                                  _selectedOptionIndex = optIdx;
                                });
                              },
                              child: Container(
                                margin: EdgeInsets.only(bottom: 12.h),
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: bgColor,
                                  border: Border.all(color: borderColor),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Row(
                                  children: [
                                    prefixIcon,
                                    SizedBox(width: 12.w),
                                    Expanded(child: Text(q.options[optIdx], style: TextStyle(color: textColor, fontSize: 14.sp, fontWeight: FontWeight.w500))),
                                  ],
                                ),
                              ),
                            );
                          })
                        ],
                      ),
                    );
                  },
                ),
              ),
              // Nút tiếp tục
              Padding(
                padding: EdgeInsets.all(16.w),
                child: SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: ElevatedButton(
                    onPressed: _selectedOptionIndex == null ? null : () async {
                      if (!_isAnswerChecked) {
                        try {
                          final alphas = ['A', 'B', 'C', 'D', 'E'];
                          final submitUseCase = ref.read(submitWrongQuestionProvider);
                          final isSuccess = await submitUseCase.call(questions[_currentIndex].id, alphas[_selectedOptionIndex!]);
                          setState(() {
                            _isAnswerChecked = true;
                          });
                          if (isSuccess) {
                            ref.invalidate(getTotalWrongCountProvider);
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
                        }
                      } else {
                        if (_currentIndex < questions.length - 1) {
                          _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                        } else {
                          ref.invalidate(getAllWrongQuestionsProvider);
                          Navigator.pop(context); // Hoàn thành
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedOptionIndex != null ? AppColor.buttonPrimary : AppColor.brandAccent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
                    child: Text(_isAnswerChecked ? "Tiếp tục" : "Kiểm tra", style: TextStyle(color: _selectedOptionIndex != null ? Colors.white : AppColor.brandPrimary, fontSize: 16.sp, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlphaIcon(int index, bool isSelected) {
    const alphas = ['A', 'B', 'C', 'D', 'E'];
    return Container(
      width: 36.w, height: 36.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: isSelected ? AppColor.buttonPrimary : AppColor.border, shape: BoxShape.circle),
      child: Text(alphas[index], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp, color: isSelected ? Colors.white : AppColor.textMuted)),
    );
  }

  Widget _buildStatusIcon(IconData icon, Color color) {
    return Container(
      width: 36.w, height: 36.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}
