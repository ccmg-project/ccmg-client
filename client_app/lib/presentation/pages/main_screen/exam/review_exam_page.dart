import 'dart:convert';
import 'dart:math';
import 'package:client_app/presentation/atoms/assets/app_icons.dart';
import 'package:client_app/logic/controllers/dictionary.controller.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/models/dictionary.model.dart';
import 'package:client_app/logic/models/exam_history.model.dart';
import 'package:client_app/logic/models/listquestion.model.dart'; 
import 'package:client_app/presentation/pages/main_screen/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/widget/modal/show_modal.dart';
import 'package:client_app/logic/providers/remote_config_provider.dart';

class ReviewExamPage extends ConsumerStatefulWidget {
  final String courseId;
  final String examId;
  final ExamHistory? history;
  final String examName;
  final Map<String, String?> userAnswers;

  const ReviewExamPage({
    super.key,
    required this.courseId,
    required this.examId,
    required this.userAnswers,
    this.history,
    required this.examName,
  });

  @override
  ConsumerState<ReviewExamPage> createState() => _ReviewExamPageState();
}

class _ReviewExamPageState extends ConsumerState<ReviewExamPage> {
  final ExamController _examController = ExamController();
  final DictionaryController _dictController = DictionaryController();

  int _currentQuestionIndex = 0;
  bool _showExplanation = false; 

  late Future<Map<String, dynamic>> _dataFuture;
  List<ListQuestion> _questions = [];
  List<DictionaryTerm> _dictionary = [];

  static const Color correctGreen = Color(0xFF22C55E);
  static const Color correctBg = Color(0xFFF0FDF4); 
  static const Color wrongRed = Color(0xFFEF4444);
  static const Color wrongBg = Color(0xFFFEF2F2); 
  static const Color explanationYellow = Color(0xFFFEF9C3); 
  static const Color explanationBorder = Color(0xFFFDE047); 
  static const Color circleBlueGray = Color(0xFFD0DEE8); // Màu xanh lơ nhạt

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadInitialData();
  }

  Future<Map<String, dynamic>> _loadInitialData() async {
    final results = await Future.wait([
      _loadQuestions(),
      _dictController.getAllTerms(),
    ]);

    return {
      'questions': results[0] as List<ListQuestion>,
      'dictionary': results[1] as List<DictionaryTerm>,
    };
  }

  Future<List<ListQuestion>> _loadQuestions() async {
    final exam = await _examController.getExamDetails(
      courseId: widget.courseId,
      examId: widget.examId,
    );
    if (exam == null || exam.questions.isEmpty) return [];
    return await _examController.getQuestionsByIds(
      courseId: widget.courseId,
      questionIds: exam.questions.keys.toList(),
    );
  }

  void _goToNextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _showExplanation = false; 
      });
    }
  }

  void _goToPreviousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
        _showExplanation = false;
      });
    }
  }

  void _onLightbulbTapped(ListQuestion currentQuestion) {
    if (_showExplanation) {
      setState(() => _showExplanation = false);
      return;
    }
    final remoteConfig = ref.read(remoteConfigProvider);
    void action() {
      if (mounted) setState(() => _showExplanation = true);
    }
    if (!remoteConfig.showAd) {
      action();
      return;
    }
    try {
      final String rawJson = remoteConfig.videoUrl;
      List<dynamic> videoPaths = jsonDecode(rawJson);
      if (videoPaths.isNotEmpty) {
        String selectedPath = videoPaths[Random().nextInt(videoPaths.length)].toString();
        showTikTokAd(context, selectedPath.trim(), remoteConfig.openUrl, action);
      } else {
        action();
      }
    } catch (e) {
      action(); 
    }
  }

  void _showQuestionsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
          ),
          child: DraggableScrollableSheet(
            initialChildSize: 0.75,
            maxChildSize: 0.95,
            minChildSize: 0.5,
            expand: false,
            builder: (context, scrollController) {
              return Column(
                children: [
                  SizedBox(height: 12.h),
                  Container(width: 45.w, height: 5.h, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10.r))),
                  SizedBox(height: 20.h),
                  Text("Danh sách câu hỏi", style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w800, color: const Color(0xFF1E293B))),
                  SizedBox(height: 20.h),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      itemCount: _questions.length,
                      itemBuilder: (context, index) {
                        final q = _questions[index];
                        final selectedIdxStr = widget.userAnswers[q.id];
                        final userIdx = selectedIdxStr != null ? int.tryParse(selectedIdxStr) : null;

                        final bool isAnswered = userIdx != null;
                        final bool isCorrect = isAnswered && userIdx == q.correctIndex;
                        final bool isWrong = isAnswered && userIdx != q.correctIndex;
                        final bool isCurrent = index == _currentQuestionIndex;

                        Color rowBgColor = Colors.white;
                        Color rowBorderColor = const Color(0xFFF1F5F9);
                        if (isCurrent) {
                          rowBgColor = const Color(0xFFFEF3C7);
                          rowBorderColor = const Color(0xFFFBBF24);
                        } else if (isCorrect) {
                          rowBgColor = const Color(0xFFF0FDF4);
                          rowBorderColor = const Color(0xFF22C55E);
                        } else if (isWrong) {
                          rowBgColor = const Color(0xFFFEF2F2);
                          rowBorderColor = const Color(0xFFEF4444);
                        }

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _currentQuestionIndex = index;
                              _showExplanation = false;
                            });
                            Navigator.pop(context);
                          },
                          child: Container(
                            margin: EdgeInsets.only(bottom: 12.h),
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                            decoration: BoxDecoration(
                              color: rowBgColor,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(color: rowBorderColor, width: 1.5),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(
                                  isCurrent ? Icons.bookmark : Icons.bookmark_border_rounded, 
                                  color: isCurrent ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1), 
                                  size: 24.sp,
                                ),
                                SizedBox(width: 12.w),
                                SizedBox(
                                  width: 55.w,
                                  child: Text(
                                    "Câu ${index + 1}",
                                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.sp, color: const Color(0xFF1E293B)),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                ...List.generate(4, (i) {
                                  final label = String.fromCharCode(65 + i);
                                  bool isCorrectOpt = i == q.correctIndex;
                                  bool isSelected = i == userIdx;

                                  Color circleBg = circleBlueGray;
                                  Color textColor = const Color(0xFF1E293B);
                                  Color borderCol = Colors.transparent;

                                  if (isCorrectOpt) {
                                    circleBg = correctGreen;
                                    textColor = Colors.white;
                                    borderCol = correctGreen;
                                  } else if (isSelected && !isCorrectOpt) {
                                    circleBg = wrongRed;
                                    textColor = Colors.white;
                                    borderCol = wrongRed;
                                  }

                                  return Container(
                                    margin: EdgeInsets.only(right: 12.w), 
                                    width: 38.w,
                                    height: 38.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: circleBg,
                                      border: borderCol != Colors.transparent ? Border.all(color: borderCol, width: 1.2) : null,
                                    ),
                                    child: Center(
                                      child: Text(
                                        label, 
                                        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800, color: textColor),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 30.h),
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(30.r),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        decoration: BoxDecoration(
                          color: circleBlueGray, 
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        child: Center(
                          child: Text(
                            "ĐÓNG",
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColor.buttonprimaryCol)));
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const Scaffold(body: Center(child: Text("Lỗi tải kết quả bài thi.")));
        }
        _questions = snapshot.data!['questions'];
        _dictionary = snapshot.data!['dictionary'];
        return _buildReviewContent(context);
      },
    );
  }

  Widget _buildReviewContent(BuildContext context) {
    if (_questions.isEmpty) return const SizedBox();
    final currentQuestion = _questions[_currentQuestionIndex];
    final String? selectedIndexStr = widget.userAnswers[currentQuestion.id];
    final int? userSelectedIndex = selectedIndexStr != null ? int.tryParse(selectedIndexStr) : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20)),
        title: const Text("Chi tiết bài làm", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Câu hỏi ${_currentQuestionIndex + 1} :", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  GestureDetector(
                    onTap: () => _onLightbulbTapped(currentQuestion),
                    child: Icon(_showExplanation ? Icons.highlight_off : Icons.lightbulb_outline, color: Colors.orange, size: 28),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity, padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
                child: Text(currentQuestion.content, style: const TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w600)),
              ),
              if (_showExplanation)
                Container(
                  margin: const EdgeInsets.only(top: 16), padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: explanationYellow, border: Border.all(color: explanationBorder, width: 1.5), borderRadius: BorderRadius.circular(12)),
                  child: Text(currentQuestion.explanation ?? 'Chưa có giải thích.', style: const TextStyle(fontSize: 14, height: 1.5)),
                ),
              const SizedBox(height: 24),
              ...List.generate(currentQuestion.answers.length, (index) {
                return _buildAnswerBox(
                  index: index, label: String.fromCharCode(65 + index), answer: currentQuestion.answers[index],
                  userSelectedIndex: userSelectedIndex, correctIndex: currentQuestion.correctIndex,
                );
              }),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey.shade200))),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _navBtn("Prev", Icons.arrow_back_ios_new_rounded, _currentQuestionIndex > 0 ? _goToPreviousQuestion : null),
              Row(children: [
                _circleNavButton(Icons.list_rounded, _showQuestionsSheet),
                const SizedBox(width: 12),
                _circleNavButton(Icons.bookmark_border_rounded, () {}),
              ]),
              _navBtn("Next", Icons.arrow_forward_ios_rounded, _currentQuestionIndex < _questions.length - 1 ? _goToNextQuestion : null, isNext: true),
            ],
          ),
        ),
      ),
    );
  }

  // --- HÀM NAV BTN ĐƯỢC CHỈNH LẠI CÓ NỀN ---
  Widget _navBtn(String txt, IconData ic, VoidCallback? fn, {bool isNext = false}) {
    bool isActive = fn != null;
    return InkWell(
      onTap: fn,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isActive ? circleBlueGray : Colors.grey.shade100, // Màu nền xanh lơ nhạt
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            if (!isNext) Icon(ic, color: isActive ? const Color(0xFF1E293B) : Colors.grey.shade400, size: 16.sp),
            if (!isNext) SizedBox(width: 6.w),
            Text(txt, style: TextStyle(color: isActive ? const Color(0xFF1E293B) : Colors.grey.shade400, fontWeight: FontWeight.bold, fontSize: 15.sp)),
            if (isNext) SizedBox(width: 6.w),
            if (isNext) Icon(ic, color: isActive ? const Color(0xFF1E293B) : Colors.grey.shade400, size: 16.sp),
          ],
        ),
      ),
    );
  }

  Widget _circleNavButton(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 46.w, height: 46.w,
      decoration: BoxDecoration(color: circleBlueGray, borderRadius: BorderRadius.circular(12.r)),
      child: Icon(icon, color: const Color(0xFF1E293B), size: 24.sp),
    ),
  );

  Widget _buildAnswerBox({required int index, required String label, required String answer, required int? userSelectedIndex, required int correctIndex}) {
    final bool isUser = userSelectedIndex == index;
    final bool isCorrect = correctIndex == index;
    Color bg = Colors.white; Color border = Colors.grey.shade200; Color cBg = circleBlueGray; Color cText = const Color(0xFF1E293B); Color aText = Colors.black87;
    if (isCorrect) { bg = correctBg; border = correctGreen; cBg = correctGreen; cText = Colors.white; aText = correctGreen; }
    else if (isUser) { bg = wrongBg; border = wrongRed; cBg = wrongRed; cText = Colors.white; aText = wrongRed; }

    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: border, width: isCorrect || isUser ? 1.5 : 1.0)),
      child: Row(children: [
        Container(width: 38.w, height: 38.w, decoration: BoxDecoration(color: cBg, shape: BoxShape.circle), child: Center(child: Text(label, style: TextStyle(color: cText, fontWeight: FontWeight.bold, fontSize: 15.sp)))),
        const SizedBox(width: 16),
        Expanded(child: Text(answer, style: TextStyle(color: aText, fontSize: 15.sp, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}