import 'package:client_app/presentation/pages/main_screen/exam/total_exam_page.dart';
import 'package:client_app/widget/modal/show_modal.dart';
import 'package:flutter/material.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/logic/models/exam.model.dart';
import 'package:client_app/logic/models/listquestion.model.dart';
import 'dart:async';

class InsideExamPage extends StatefulWidget {
  final String courseId;
  final String examId;

  const InsideExamPage({
    super.key,
    required this.courseId,
    required this.examId,
  });

  @override
  State<InsideExamPage> createState() => _InsideExamPageState();
}

class _InsideExamPageState extends State<InsideExamPage> {
  final ExamController _examController = ExamController();

  int _currentQuestionIndex = 0;
  Map<String, String?> _userAnswers = {};
  Set<String> _bookmarkedQuestions = {}; 

  List<ListQuestion> _questions = [];
  Exam? _examDetails;
  bool _isLoading = true;

  Timer? _timer;
  int _remainingSeconds = 0;
  late DateTime _startTime;

  final PageController _pageController = PageController(); // lướt trang

  static const Color primaryNavy = Color(0xFF1E3365); 
  static const Color backgroundLight = Color(0xFFF4F6F9); 
  static const Color bookmarkYellow = Color(0xFFF59E0B); 
  static const Color circleBlueGray = Color(0xFFD0DEE8); // Màu xanh lơ nhạt

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final exam = await _examController.getExamDetails(
        courseId: widget.courseId,
        examId: widget.examId,
      );
      if (exam == null || exam.questions.isEmpty) {
        setState(() => _isLoading = false);
        return;
      }
      final questionIds = exam.questions.keys.toList();
      final allQuestions = await _examController.getQuestionsByIds(
        courseId: widget.courseId,
        questionIds: questionIds,
      );
      if (!mounted) return;
      setState(() {
        _examDetails = exam;
        _questions = allQuestions;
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

  void _autoSubmitExam() {
    int correctCount = 0;
    for (var q in _questions) {
      final selectedIdx = _userAnswers[q.id];
      if (selectedIdx != null && int.parse(selectedIdx) == q.correctIndex) {
        correctCount++;
      }
    }
    final int secondsSpent = DateTime.now().difference(_startTime).inSeconds;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => TotalExamPage(
          courseId: widget.courseId,
          examId: widget.examId,
          examName: _examDetails?.name ?? "Kết quả",
          totalQuestions: _questions.length,
          correctAnswers: correctCount,
          durationMinutes: _examDetails?.durationSeconds ?? 0,
          userAnswers: _userAnswers.cast<String, String>(),
          actualTimeSaved: secondsSpent,
        ),
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose(); // lướt trang
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: primaryNavy)));
    }

    final currentQuestion = _questions[_currentQuestionIndex];
    // final selectedIdx = _userAnswers[currentQuestion.id];
    final isCurrentBookmarked = _bookmarkedQuestions.contains(currentQuestion.id);

    return Scaffold(
      backgroundColor: backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 24),
          onPressed: () => showBackModalExam(context),
        ),
        title: const Text("Làm bài kiểm tra", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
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
                const Icon(Icons.access_time, size: 22, color: Colors.black87),
                const SizedBox(width: 6),
                Text(
                  _formatTime(_remainingSeconds),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87),
                ),
                const SizedBox(width: 12),
                Container(width: 1, height: 16, color: Colors.grey.shade400),
                const SizedBox(width: 12),
                Text(
                  "${_userAnswers.length} / ${_questions.length} câu",
                  style: const TextStyle(color: Colors.black54, fontSize: 15),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () => showSuccessModalExam(context, onConfirm: _autoSubmitExam),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryNavy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Nộp bài", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ],
            ),
          ),
      //     Expanded(
      //       child: SingleChildScrollView(
      //         padding: const EdgeInsets.all(20),
      //         child: Column(
      //           crossAxisAlignment: CrossAxisAlignment.start,
      //           children: [
      //             Text(
      //               "Câu hỏi ${_currentQuestionIndex + 1}:",
      //               style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryNavy),
      //             ),
      //             const SizedBox(height: 16),
      //             Container(
      //               width: double.infinity,
      //               padding: const EdgeInsets.all(20),
      //               decoration: BoxDecoration(
      //                 color: Colors.white,
      //                 borderRadius: BorderRadius.circular(16),
      //               ),
      //               child: Text(
      //                 currentQuestion.content,
      //                 style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
      //               ),
      //             ),
      //             const SizedBox(height: 24),
      //             ...List.generate(currentQuestion.answers.length, (index) {
      //               final label = String.fromCharCode(65 + index);
      //               return _answerUI(
      //                 index.toString(),
      //                 label,
      //                 currentQuestion.answers[index],
      //                 selectedIdx,
      //                 currentQuestion.id,
      //               );
      //             }),
      //           ],
      //         ),
      //       ),
      //     ),
      //   ],
      // ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _questions.length,
              onPageChanged: (index) {
                // Cập nhật lại thanh điều hướng (Next/Prev) và trạng thái Bookmark khi vuốt trang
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
                        "Câu hỏi ${index + 1}:", // Sử dụng biến index của PageView
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryNavy),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          question.content,
                          style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ...List.generate(question.answers.length, (ansIndex) {
                        final label = String.fromCharCode(65 + ansIndex);
                        return _answerUI(
                          ansIndex.toString(),
                          label,
                          question.answers[ansIndex],
                          selectedAnsIdx, // Dùng biến cục bộ trong PageView
                          question.id,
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
              // --- NÚT PREV ---
              InkWell(
                // onTap: _currentQuestionIndex > 0 ? () => setState(() => _currentQuestionIndex--) : null,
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
                    color: _currentQuestionIndex > 0 ? circleBlueGray : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.arrow_back_ios_new_rounded, color: _currentQuestionIndex > 0 ? const Color(0xFF1E293B) : Colors.grey.shade400, size: 16),
                      const SizedBox(width: 6),
                      Text("Prev", style: TextStyle(color: _currentQuestionIndex > 0 ? const Color(0xFF1E293B) : Colors.grey.shade400, fontWeight: FontWeight.bold, fontSize: 15)),
                    ],
                  ),
                ),
              ),

              Row(
                children: [
                  // Nút List
                  _circleNavButton(
                    Icons.list_rounded,
                        () {
                      // Giữ nguyên logic mở Bottom Sheet
                      showListAnswerBottomSheet(
                        context,
                        questions: _questions,
                        userAnswers: _userAnswers,
                        currentQuestionIndex: _currentQuestionIndex,
                        bookmarkedQuestions: _bookmarkedQuestions,
                        onJumpToQuestion: (index) {
                          // setState(() => _currentQuestionIndex = index);
                          _pageController.jumpToPage(index);
                        },
                        onToggleBookmark: (qId) {
                          setState(() {
                            if (_bookmarkedQuestions.contains(qId)) {
                              _bookmarkedQuestions.remove(qId);
                            } else {
                              _bookmarkedQuestions.add(qId);
                            }
                          });
                        },
                        isReview: false,
                      );
                    },
                    // Nếu hàm _circleNavButton hỗ trợ đổi màu, truyền màu vào đây
                    // Ví dụ: color: isCurrentBookmarked ? const Color(0xFFFEF3C7) : circleBlueGray,
                  ),

                  const SizedBox(width: 12),

                  // Bookmark
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        // currentQuestion.id là ID của câu hỏi hiện tại bạn đang xem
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
                        // Đổi màu nền khi được bookmark
                        color: isCurrentBookmarked ? const Color(0xFFFEF3C7) : circleBlueGray,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        // Đổi Icon từ rỗng sang đầy khi được bookmark
                        isCurrentBookmarked ? Icons.bookmark : Icons.bookmark_border_rounded,
                        color: isCurrentBookmarked ? bookmarkYellow : const Color(0xFF1E293B),
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
              
              // --- NÚT NEXT ---
              InkWell(
                // onTap: _currentQuestionIndex < _questions.length - 1 ? () => setState(() => _currentQuestionIndex++) : null,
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
                    color: _currentQuestionIndex < _questions.length - 1 ? circleBlueGray : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Text("Next", style: TextStyle(color: _currentQuestionIndex < _questions.length - 1 ? const Color(0xFF1E293B) : Colors.grey.shade400, fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(width: 6),
                      Icon(Icons.arrow_forward_ios_rounded, color: _currentQuestionIndex < _questions.length - 1 ? const Color(0xFF1E293B) : Colors.grey.shade400, size: 16),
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
        width: 46, height: 46,
        decoration: BoxDecoration(
          color: circleBlueGray, 
          borderRadius: BorderRadius.circular(12), 
        ),
        child: Icon(icon, color: const Color(0xFF1E293B), size: 24),
      ),
    );
  }

  Widget _answerUI(String indexKey, String label, String text, String? selectedIdx, String qid) {
    final isSelected = selectedIdx == indexKey;
    return GestureDetector(
      onTap: () => setState(() => _userAnswers[qid] = isSelected ? null : indexKey),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primaryNavy : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: isSelected ? primaryNavy : circleBlueGray,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF1E293B),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontSize: 15, color: Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }
}