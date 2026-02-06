import 'package:client_app/config/assets/app_icons.dart';
import 'package:client_app/config/themes/app_color.dart';
import 'package:client_app/views/main_screen/exam/total_exam_page.dart';
import 'package:client_app/widget/modal/show_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/controllers/exam.controller.dart';
import 'package:client_app/models/exam.model.dart';
import 'package:client_app/models/listquestion.model.dart'; // Import model này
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
  // _userAnswers lưu: { "id_cau_hoi": "index_dap_an" } ví dụ {"abc": "0"} là chọn A
  Map<String, String?> _userAnswers = {};

  List<ListQuestion> _questions = [];
  Exam? _examDetails;
  bool _isLoading = true;

  Timer? _timer;
  int _remainingSeconds = 0;
  late DateTime _startTime;

  Set<int> flaggedQuestions = {};

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _loadInitialData();
  }

  // Tải dữ liệu từ listquestion
  Future<void> _loadInitialData() async {
    try {
      // 1. Lấy thông tin chi tiết của Exam (bao gồm list IDs câu hỏi)
      final exam = await _examController.getExamDetails(
        courseId: widget.courseId,
        examId: widget.examId,
      );

      if (exam == null || exam.questions.isEmpty) {
        setState(() => _isLoading = false);
        return;
      }

      // 2. Lấy danh sách tất cả ID
      final questionIds = exam.questions.keys.toList();

      // 3. Load TOÀN BỘ nội dung câu hỏi ngay lập tức
      // Không chia batch, không delay vì 30-40 câu là rất ít
      final allQuestions = await _examController.getQuestionsByIds(
        courseId: widget.courseId,
        questionIds: questionIds,
      );

      if (!mounted) return;

      // 4. Khi đã có đủ dữ liệu mới bắt đầu cho người dùng vào bài
      setState(() {
        _examDetails = exam;
        _questions = allQuestions;
        _remainingSeconds = exam.durationSeconds; // Chuyển sang giây nếu duration là phút
        _isLoading = false; // Tắt loading ở đây
      });

      _startTimer();
    } catch (e) {
      debugPrint("Error loading exam: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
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

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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
        builder:
            (_) => TotalExamPage(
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
    if (totalSeconds <= 0) return "00:00";

    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    final hoursStr = hours.toString().padLeft(2, '0');
    final minutesStr = minutes.toString().padLeft(2, '0');
    final secondsStr = seconds.toString().padLeft(2, '0');

    // Nếu có giờ thì hiển thị cả 3 cụm, không thì chỉ hiển thị Phút:Giây
    if (hours > 0) {
      return '$hoursStr:$minutesStr:$secondsStr';
    } else {
      return '$minutesStr:$secondsStr';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColor.buttonprimaryCol),
        ),
      );
    }

    if (_questions.isEmpty) {
      return const Scaffold(body: Center(child: Text("Không có dữ liệu.")));
    }

    final currentQuestion = _questions[_currentQuestionIndex];
    final String? selectedIdx = _userAnswers[currentQuestion.id];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await showBackModalExam(context);
      },
      child: Scaffold(
        backgroundColor: const Color(0xffD9D9D9),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          toolbarHeight: 80,
          title: Row(
            children: [
              IconButton(
                onPressed: () => showBackModalExam(context),
                icon: Image.asset(AppIcons.imgBack),
              ),
              const Spacer(),
              Text(
                _formatTime(_remainingSeconds),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
              const Spacer(),
              Text(
                "Câu ${_currentQuestionIndex + 1}/${_questions.length}",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed:
                    () =>
                    showSuccessModalExam(context, onConfirm: _autoSubmitExam),
                icon: const Icon(Icons.done, color: Colors.white),
              ),
            ],
          ),
          backgroundColor: AppColor.buttonprimaryCol,
          elevation: 4,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(20)),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(30, 10, 30, 0),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        Container(
                          constraints: BoxConstraints(minHeight: 150.h),
                          width: double.infinity,
                          padding: EdgeInsets.all(20.h),
                          decoration: BoxDecoration(
                            boxShadow: const [
                              BoxShadow(
                                blurRadius: 8,
                                color: Colors.black38,
                                offset: Offset(0, 8),
                              ),
                            ],
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: const Border(
                              left: BorderSide(
                                color: AppColor.buttonprimaryCol,
                                width: 6,
                              ),
                            ),
                          ),
                          child: Text(
                            currentQuestion.content,
                            style: TextStyle(fontSize: 18.sp),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // List đáp án
                        ...List.generate(currentQuestion.answers.length, (index) {
                          final label = String.fromCharCode(
                            65 + index,
                          ); // A, B, C, D
                          return _buildAnswerBox(
                            index.toString(), // Truyền "0", "1", "2"...
                            "$label. ${currentQuestion.answers[index]}",
                            selectedIdx,
                            currentQuestion.id,
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(color: Colors.white),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color:
                    _currentQuestionIndex > 0
                        ? AppColor.primaryBlue
                        : Colors.grey,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed:
                    _currentQuestionIndex > 0
                        ? () => setState(() => _currentQuestionIndex--)
                        : null,
                    icon: const Icon(
                      Icons.arrow_back,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    // BIẾN ĐỔI: Chuyển index ("0", "1") thành nhãn ("A", "B") để BottomSheet tô màu
                    final List<String?> mappedAnswers =
                    _questions.map((q) {
                      final idx = _userAnswers[q.id];
                      if (idx == null) return null;
                      return String.fromCharCode(
                        65 + int.parse(idx),
                      ); // Trả về "A", "B"...
                    }).toList();

                    showListAnswerBottomSheet(
                      context,
                      questions: _questions, // Truyền cả danh sách Model
                      userAnswers: _userAnswers, // Truyền Map dữ liệu gốc
                      currentQuestionIndex: _currentQuestionIndex,
                      flaggedQuestions: flaggedQuestions,
                      isReview: false, // Chế độ đang làm bài
                      onJumpToQuestion: (newIndex) {
                        setState(() => _currentQuestionIndex = newIndex);
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.buttonprimaryCol,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    "Danh sách câu hỏi",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color:
                    _currentQuestionIndex < _questions.length - 1
                        ? AppColor.primaryBlue
                        : Colors.grey,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed:
                    _currentQuestionIndex < _questions.length - 1
                        ? () => setState(() => _currentQuestionIndex++)
                        : null,
                    icon: const Icon(
                      Icons.arrow_forward,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerBox(
    String indexKey,
    String content,
    String? selectedIdx,
    String questionId,
  ) {
    final bool isSelected = selectedIdx == indexKey;
    return InkWell(
      onTap:
          () => setState(
            () => _userAnswers[questionId] = isSelected ? null : indexKey,
          ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: isSelected ? AppColor.buttonprimaryCol : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                blurRadius: 8,
                color: Colors.black38,
                offset: Offset(0, 8),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.h, vertical: 15.h),
          child: Text(
            content,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
              fontSize: 19.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
