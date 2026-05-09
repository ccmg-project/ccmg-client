import 'dart:async';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/core/tokens/app_typography.dart';
import 'package:client_app/core/routes/app_routes.dart';
import 'package:client_app/core/routes/app_navigator.dart';
import 'package:client_app/logic/exam/domain/entities/exam.entity.dart';
import 'package:client_app/logic/exam/domain/entities/listquestion.entity.dart';
import 'package:client_app/logic/exam/providers/exam_provider.dart';
import 'package:client_app/presentation/molecules/exam/answer_option_button.dart';
import 'package:client_app/presentation/molecules/exam/timer_countdown.dart';
import 'package:client_app/logic/exam/data/models/listquestion.model.dart';
import 'package:client_app/widget/modal/show_modal.dart';
import 'package:client_app/widget/smarttext.dart';
import 'package:client_app/logic/dictionary/domain/entities/dictionary_entity.dart';
import 'package:client_app/logic/dictionary/providers/dictionary_provider.dart';
import 'package:client_app/logic/bookmark/providers/bookmark_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class InsideExamPage extends ConsumerStatefulWidget {
  final String examId;
  final String examName;
  final int examDuration;
  final int numberOfQuestions;
  final int? passScore;

  const InsideExamPage({
    super.key,
    required this.examId,
    required this.examName,
    required this.examDuration,
    required this.numberOfQuestions,
    this.passScore,
  });

  @override
  ConsumerState<InsideExamPage> createState() => _InsideExamPageState();
}

class _InsideExamPageState extends ConsumerState<InsideExamPage> {
  int _currentQuestionIndex = 0;
  final Map<String, String?> _userAnswers = {};
  final Set<String> _bookmarkedQuestions = {};

  List<ListQuestion> _questions = [];
  bool _isLoading = true;

  Timer? _timer;
  int _remainingSeconds = 0;
  late DateTime _startTime;

  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final exam = await ref.read(examByIdProvider(widget.examId).future);
      
      final List<ListQuestion> examQuestions = [];
      bool hasPopulatedQuestions = false;

      // Ưu tiên dùng dữ liệu câu hỏi đã được populate sẵn trong đề thi
      for (var qData in exam.questions.values) {
        if (qData is Map && qData.containsKey('content')) {
          hasPopulatedQuestions = true;
          examQuestions.add(ListQuestionModel.fromJson(Map<String, dynamic>.from(qData)));
        }
      }

      // Nếu không có data populate, fallback về cách cũ (tìm trong tất cả câu hỏi theo category)
      if (!hasPopulatedQuestions && exam.questions.isNotEmpty) {
        final allQuestions = await ref.read(questionsByCategoryProvider(exam.category).future);
        for (var qId in exam.questions.keys) {
          final q = allQuestions.where((element) => element.id == qId).firstOrNull;
          if (q != null) examQuestions.add(q);
        }
      }

      if (!mounted) return;
      setState(() {
        _questions = examQuestions;
        _remainingSeconds = exam.durationSeconds;
        _isLoading = false;
      });
      _startTimer();
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _startTimer() {
    if (_remainingSeconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
        _autoSubmitExam();
      }
    });
  }

  void _autoSubmitExam() async {
    int correctCount = 0;
    for (var q in _questions) {
      final selectedIdx = _userAnswers[q.id];
      if (selectedIdx != null && int.parse(selectedIdx) == q.correctIndex) {
        correctCount++;
      }
    }
    final int secondsSpent = DateTime.now().difference(_startTime).inSeconds;

    if (!mounted) return;
    
    AppNavigator.pushReplacementNamed(
      context,
      RouteName.totalExam,
      arguments: {
        'examId': widget.examId,
        'examName': widget.examName,
        'totalQuestions': _questions.length,
        'correctAnswers': correctCount,
        'durationMinutes': widget.examDuration,
        'userAnswers': _userAnswers.cast<String, String?>(),
        'actualTimeSaved': secondsSpent,
        'questionOrder': _questions.map((q) => q.id).toList(),
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    ref.invalidate(getMyBookmarksProvider);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColor.examPrimaryNavy)));
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.examName)),
        body: const Center(child: Text("Không tìm thấy câu hỏi cho đề thi này")),
      );
    }

    final currentQuestion = _questions[_currentQuestionIndex];
    final isCurrentBookmarked = _bookmarkedQuestions.contains(currentQuestion.id);

    final dictAsync = ref.watch(dictionaryListProvider);
    final List<DictionaryEntity> dictionary = dictAsync.value ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColor.textPrimary, size: 24),
          onPressed: () => showBackModalExam(context),
        ),
        title: Text(
          "Làm bài kiểm tra",
          style: AppTypography.heading4.copyWith(
            color: AppColor.textPrimary,
            fontSize: 18.sp,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                TimerCountdown(
                  remainingSeconds: _remainingSeconds,
                  color: AppColor.examPrimaryNavy,
                ),
                const SizedBox(width: 12),
                Container(width: 1, height: 16.h, color: AppColor.gray400),
                const SizedBox(width: 12),
                Text(
                  "${_userAnswers.length} / ${_questions.length} câu",
                  style: AppTypography.caption.copyWith(color: AppColor.textSecondary, fontSize: 15.sp),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () => showSuccessModalExam(context, onConfirm: _autoSubmitExam),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.examPrimaryNavy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  ),
                  child: Text(
                    "Nộp bài",
                    style: AppTypography.buttonText.copyWith(fontSize: 15.sp),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _questions.length,
              onPageChanged: (index) {
                setState(() {
                  _currentQuestionIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final question = _questions[index];
                final selectedAnsIdx = _userAnswers[question.id];

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Câu hỏi ${index + 1}:",
                        style: AppTypography.heading4.copyWith(
                          fontSize: 18.sp,
                          color: AppColor.examPrimaryNavy,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: SmartText(
                          text: question.content,
                          dictionary: dictionary,
                          onTermTap: (term) => showTermDetailModal(context, term),
                          style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ...List.generate(question.answers.length, (ansIndex) {
                        final label = String.fromCharCode(65 + ansIndex);
                        final status = selectedAnsIdx == ansIndex.toString()
                              ? AnswerStatus.selected
                              : AnswerStatus.unselected;
                        return AnswerOptionButton(
                          label: label,
                          content: question.answers[ansIndex],
                          status: status,
                          dictionary: dictionary,
                          onTermTap: (term) => showTermDetailModal(context, term),
                          onTap: () {
                            setState(() {
                              if (selectedAnsIdx == ansIndex.toString()) {
                                _userAnswers.remove(question.id);
                              } else {
                                _userAnswers[question.id] = ansIndex.toString();
                              }
                            });
                          },
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: _currentQuestionIndex > 0 ? () {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                } : null,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: _currentQuestionIndex > 0 ? AppColor.examCircleBlueGray : AppColor.gray100,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.arrow_back_ios_new_rounded, color: _currentQuestionIndex > 0 ? AppColor.examPrimaryNavy : AppColor.gray400, size: 16.sp),
                      SizedBox(width: 6.w),
                      Text(
                        "Prev",
                        style: AppTypography.heading4.copyWith(
                          color: _currentQuestionIndex > 0 ? AppColor.examPrimaryNavy : AppColor.gray400,
                          fontSize: 15.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  _circleNavButton(
                    Icons.list_rounded,
                    () {
                      showListAnswerBottomSheet(
                        context,
                        questions: _questions,
                        userAnswers: _userAnswers,
                        currentQuestionIndex: _currentQuestionIndex,
                        bookmarkedQuestions: _bookmarkedQuestions,
                        onJumpToQuestion: (index) {
                          _pageController.jumpToPage(index);
                        },
                        onToggleBookmark: (qId) {
                          final isCurrentlyBookmarked = _bookmarkedQuestions.contains(qId);
                          ref.read(bookmarkActionNotifierProvider.notifier).toggleBookmark(qId, isCurrentlyBookmarked);
                          setState(() {
                            if (isCurrentlyBookmarked) {
                              _bookmarkedQuestions.remove(qId);
                            } else {
                              _bookmarkedQuestions.add(qId);
                            }
                          });
                        },
                        isReview: false,
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      ref.read(bookmarkActionNotifierProvider.notifier).toggleBookmark(currentQuestion.id, isCurrentBookmarked);
                      setState(() {
                        if (isCurrentBookmarked) {
                          _bookmarkedQuestions.remove(currentQuestion.id);
                        } else {
                          _bookmarkedQuestions.add(currentQuestion.id);
                        }
                      });
                    },
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: isCurrentBookmarked ? const Color(0xFFFEF3C7) : AppColor.examCircleBlueGray,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        isCurrentBookmarked ? Icons.bookmark : Icons.bookmark_border_rounded,
                        color: isCurrentBookmarked ? AppColor.examBookmarkYellow : AppColor.examPrimaryNavy,
                        size: 24.sp,
                      ),
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: _currentQuestionIndex < _questions.length - 1 ? () {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                } : null,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: _currentQuestionIndex < _questions.length - 1 ? AppColor.examCircleBlueGray : AppColor.gray100,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    children: [
                      Text(
                        "Next",
                        style: AppTypography.heading4.copyWith(
                          color: _currentQuestionIndex < _questions.length - 1 ? AppColor.examPrimaryNavy : AppColor.gray400,
                          fontSize: 15.sp,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Icon(Icons.arrow_forward_ios_rounded, color: _currentQuestionIndex < _questions.length - 1 ? AppColor.examPrimaryNavy : AppColor.gray400, size: 16.sp),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circleNavButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46.w, height: 46.w,
        decoration: BoxDecoration(
          color: AppColor.examCircleBlueGray,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(icon, color: AppColor.examPrimaryNavy, size: 24.sp),
      ),
    );
  }
}
