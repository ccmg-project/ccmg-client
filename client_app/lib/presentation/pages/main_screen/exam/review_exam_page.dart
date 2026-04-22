import 'dart:convert';
import 'dart:math';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/core/tokens/app_typography.dart';
import 'package:client_app/core/routes/app_routes.dart';
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:client_app/logic/controllers/dictionary.controller.dart';
import 'package:client_app/logic/models/dictionary.model.dart';
import 'package:client_app/logic/exam/domain/entities/exam_history.entity.dart';
import 'package:client_app/logic/exam/domain/entities/listquestion.entity.dart';
import 'package:client_app/logic/exam/providers/exam_provider.dart';
import 'package:client_app/presentation/molecules/exam/answer_option_button.dart';
import 'package:client_app/widget/modal/show_modal.dart';
import 'package:client_app/logic/providers/remote_config_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/gestures.dart';

class ReviewExamPage extends ConsumerStatefulWidget {
  final String examId;
  final ExamHistory examResult;
  final String examName;

  const ReviewExamPage({
    super.key,
    required this.examId,
    required this.examResult,
    required this.examName,
  });

  @override
  ConsumerState<ReviewExamPage> createState() => _ReviewExamPageState();
}

class _ReviewExamPageState extends ConsumerState<ReviewExamPage> {
  final DictionaryController _dictController = DictionaryController();

  int _currentQuestionIndex = 0;
  bool _showExplanation = false; 
  DateTime? _lastAdTime; 

  late Future<Map<String, dynamic>> _dataFuture;
  List<ListQuestion> _questions = [];
  List<DictionaryTerm> _dictionary = [];

  final PageController _pageController = PageController(); 

  static const Color explanationYellow = Color(0xFFFEF9C3); 
  static const Color explanationBorder = Color(0xFFFDE047); 

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadInitialData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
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
    final exam = await ref.read(examByIdProvider(widget.examId).future);
    
    final allQuestions = await ref.read(questionsByCategoryProvider(exam.category).future);
    
    final List<ListQuestion> examQuestions = [];
    for (var qId in exam.questions.keys) {
      final q = allQuestions.where((element) => element.id == qId).firstOrNull;
      if (q != null) examQuestions.add(q);
    }
    return examQuestions;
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

    final now = DateTime.now();
    bool shouldShowAd = false;

    if (_lastAdTime == null) {
      shouldShowAd = true;
    } else if (now.difference(_lastAdTime!).inMinutes >= 5) {
      shouldShowAd = true;
    }

    if (shouldShowAd) {
      try {
        final String rawJson = remoteConfig.videoUrl;
        List<dynamic> videoPaths = jsonDecode(rawJson);
        if (videoPaths.isNotEmpty) {
          String selectedPath = videoPaths[Random().nextInt(videoPaths.length)].toString();
          showTikTokAd(context, selectedPath.trim(), remoteConfig.openUrl, action);
          _lastAdTime = DateTime.now(); 
        } else {
          action();
        }
      } catch (e) {
        action(); 
      }
    } else {
      action(); 
    }
  }

  List<InlineSpan> _parseExplanation(String text, BuildContext context) {
    List<InlineSpan> spans = [];
    final RegExp exp = RegExp(r"\{\{(.*?)\s*-\s*(.*?)\}\}");
    int lastIndex = 0;

    for (final Match match in exp.allMatches(text)) {
      if (match.start > lastIndex) {
        spans.add(TextSpan(
          text: text.substring(lastIndex, match.start),
          style: const TextStyle(color: Colors.black87, fontSize: 14, height: 1.5),
        ));
      }

      final String displayTitle = (match.group(1) ?? "").trim();
      final String dictId = (match.group(2) ?? "").trim();

      spans.add(
        TextSpan(
          text: displayTitle,
          style: const TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.bold,
            decoration: TextDecoration.underline,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              _showDictionaryDetail(dictId);
            },
        ),
      );

      lastIndex = match.end;
    }

    if (lastIndex < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastIndex),
        style: const TextStyle(color: Colors.black87, fontSize: 14, height: 1.5),
      ));
    }

    return spans;
  }

  void _showDictionaryDetail(String id) {
    final term = _dictionary.firstWhere(
      (e) => e.id == id,
      orElse: () => DictionaryTerm(id: '', term: 'Không tìm thấy', definition: 'Dữ liệu thuật ngữ này chưa được cập nhật.'),
    );

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(term.term, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 12),
            Text(term.definition, style: const TextStyle(fontSize: 15, height: 1.4)),
            const SizedBox(height: 20),
          ],
        ),
      ),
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

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(onPressed: () => AppNavigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new, color: AppColor.textPrimary, size: 20)),
        title: Text(
          "Chi tiết bài làm",
          style: AppTypography.heading4.copyWith(
            color: AppColor.textPrimary,
            fontSize: 18.sp,
          ),
        ),
      ),
      body: SafeArea(
        child: PageView.builder(
          controller: _pageController,
          itemCount: _questions.length,
          onPageChanged: (index) {
            setState(() {
              _currentQuestionIndex = index;
              _showExplanation = false;
            });
          },
          itemBuilder: (context, index) {
            final question = _questions[index];
            final String? selectedIndexStr = widget.examResult.userAnswers[question.id];
            final int? userSelectedIndex = selectedIndexStr != null ? int.tryParse(selectedIndexStr) : null;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Câu hỏi ${index + 1} :",
                        style: AppTypography.heading4.copyWith(fontSize: 18.sp),
                      ),
                      GestureDetector(
                        onTap: () => _onLightbulbTapped(question),
                        child: Icon(_showExplanation ? Icons.highlight_off : Icons.lightbulb_outline, color: Colors.orange, size: 28),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity, padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
                    child: Text(
                      question.content,
                      style: AppTypography.bodyMd.copyWith(
                        fontSize: 16.sp,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  if (userSelectedIndex == null)
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: Colors.red.shade700, size: 20),
                          const SizedBox(width: 10),
                          Text(
                            "Bạn chưa chọn đáp án cho câu hỏi này",
                            style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w600, fontSize: 13.sp),
                          ),
                        ],
                      ),
                    ),

                  if (_showExplanation)
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: explanationYellow,
                        border: Border.all(color: explanationBorder, width: 1.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: RichText(
                        text: TextSpan(
                          children: _parseExplanation(question.explanation ?? 'Chưa có giải thích.', context),
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  ...List.generate(question.answers.length, (ansIndex) {
                    final label = String.fromCharCode(65 + ansIndex);
                    final isUser = userSelectedIndex == ansIndex;
                    final isCorrect = question.correctIndex == ansIndex;

                    AnswerStatus status = AnswerStatus.unselected;
                    if (isCorrect) {
                      status = AnswerStatus.correct;
                    } else if (isUser) {
                      status = AnswerStatus.wrong;
                    }

                    return AnswerOptionButton(
                      label: label,
                      content: question.answers[ansIndex],
                      status: status,
                      onTap: () {}, 
                    );
                  }),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey.shade200))),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _navBtn(
                "Prev",
                Icons.arrow_back_ios_new_rounded,
                _currentQuestionIndex > 0 ? () {
                  _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                } : null,
              ),
              Row(
                children: [
                  _circleNavButton(Icons.list_rounded, () {
                    showListAnswerBottomSheet(
                      context,
                      questions: _questions,
                      userAnswers: widget.examResult.userAnswers,
                      currentQuestionIndex: _currentQuestionIndex,
                      bookmarkedQuestions: {}, 
                      isReview: true,        
                      hideBookmark: true,   
                      onJumpToQuestion: (index) {
                        _pageController.jumpToPage(index);
                        setState(() => _showExplanation = false);
                      },
                      onToggleBookmark: (qId) {
                      },
                    );
                  }),
                ],
              ),
              _navBtn(
                "Next",
                Icons.arrow_forward_ios_rounded,
                _currentQuestionIndex < _questions.length - 1 ? () {
                  _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                } : null,
                isNext: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navBtn(String txt, IconData ic, VoidCallback? fn, {bool isNext = false}) {
    bool isActive = fn != null;
    return InkWell(
      onTap: fn,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isActive ? AppColor.examCircleBlueGray : AppColor.gray100, 
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            if (!isNext) Icon(ic, color: isActive ? AppColor.examPrimaryNavy : AppColor.gray400, size: 16.sp),
            if (!isNext) SizedBox(width: 6.w),
            Text(
              txt,
              style: AppTypography.heading4.copyWith(
                color: isActive ? AppColor.examPrimaryNavy : AppColor.gray400,
                fontSize: 15.sp,
              ),
            ),
            if (isNext) SizedBox(width: 6.w),
            if (isNext) Icon(ic, color: isActive ? AppColor.examPrimaryNavy : AppColor.gray400, size: 16.sp),
          ],
        ),
      ),
    );
  }

  Widget _circleNavButton(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 46.w, height: 46.w,
      decoration: BoxDecoration(color: AppColor.examCircleBlueGray, borderRadius: BorderRadius.circular(12.r)),
      child: Icon(icon, color: AppColor.examPrimaryNavy, size: 24.sp),
    ),
  );
}
