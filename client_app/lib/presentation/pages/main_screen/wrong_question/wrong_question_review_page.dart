import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../logic/wrong_question/providers/wrong_question_provider.dart';

class WrongQuestionReviewPage extends ConsumerStatefulWidget {
  const WrongQuestionReviewPage({super.key});

  @override
  ConsumerState<WrongQuestionReviewPage> createState() => _WrongQuestionReviewPageState();
}

class _WrongQuestionReviewPageState extends ConsumerState<WrongQuestionReviewPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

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
          backgroundColor: const Color(0xFFF4F6F9),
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
                Text("Luyện Câu Sai", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18.sp)),
                Text("CÂU HỎI ${_currentIndex + 1}/${questions.length}", style: TextStyle(color: Colors.grey, fontSize: 12.sp)),
              ],
            ),
            actions: [
              IconButton(icon: const Icon(Icons.more_horiz, color: Colors.black), onPressed: () {}),
              IconButton(icon: const Icon(Icons.close, color: Colors.black), onPressed: () => Navigator.pop(context)),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(2.0),
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / questions.length,
                backgroundColor: Colors.grey.shade200,
                color: const Color(0xFF5A81CE),
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(), // Cấm vuốt tay, bắt bấm nút
                  onPageChanged: (idx) => setState(() => _currentIndex = idx),
                  itemCount: questions.length,
                  itemBuilder: (context, index) {
                    final q = questions[index];
                    return SingleChildScrollView(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Câu hỏi ${_currentIndex + 1}:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp, color: const Color(0xFF282F45))),
                          SizedBox(height: 12.h),
                          // Card Câu hỏi
                          Container(
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(q.content, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, height: 1.4)),
                                SizedBox(height: 16.h),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      // TODO: Hiển thị dialog/bottom sheet giải thích
                                    },
                                    icon: const Icon(Icons.lightbulb_outline, size: 16, color: Color(0xFF356999)),
                                    label: Text("Giải thích", style: TextStyle(color: const Color(0xFF356999), fontSize: 13.sp)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFE6F0F9),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                          SizedBox(height: 20.h),
                          // Danh sách đáp án
                          ...List.generate(q.options.length, (optIdx) {
                            final isCorrect = (optIdx == q.correctOptionIndex);
                            final isChosenWrong = (optIdx == q.chosenOptionIndex && !isCorrect);

                            Color bgColor = Colors.white;
                            Color borderColor = Colors.transparent;
                            Color textColor = Colors.black87;
                            Widget prefixIcon = _buildAlphaIcon(optIdx);

                            if (isCorrect) {
                              bgColor = const Color(0xFFE8F5E9); // Xanh nhạt
                              borderColor = Colors.green;
                              textColor = Colors.green.shade800;
                              prefixIcon = _buildStatusIcon(Icons.check, Colors.green);
                            } else if (isChosenWrong) {
                              bgColor = const Color(0xFFFFEBEE); // Đỏ nhạt
                              borderColor = Colors.red;
                              textColor = Colors.red.shade800;
                              prefixIcon = _buildStatusIcon(Icons.close, Colors.red);
                            }

                            return Container(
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
                    onPressed: () {
                      if (_currentIndex < questions.length - 1) {
                        _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                      } else {
                        Navigator.pop(context); // Hoàn thành
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD6E2ED), // Xanh xám nhạt như trong ảnh
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
                    child: Text("Tiếp tục", style: TextStyle(color: const Color(0xFF282F45), fontSize: 16.sp, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlphaIcon(int index) {
    const alphas = ['A', 'B', 'C', 'D', 'E'];
    return Container(
      width: 36.w, height: 36.w,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: Color(0xFFE2E8F0), shape: BoxShape.circle),
      child: Text(alphas[index], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp, color: const Color(0xFF64748B))),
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
