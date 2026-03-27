import 'dart:convert';
import 'dart:math';
import 'package:client_app/presentation/atoms/assets/app_icons.dart';
import 'package:client_app/logic/controllers/dictionary.controller.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/models/dictionary.model.dart';
import 'package:client_app/logic/models/exam_history.model.dart';
import 'package:client_app/logic/models/listquestion.model.dart'; // Đảm bảo import model này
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

  // userAnswers lưu: { "question_id": "index_chuỗi" } ví dụ {"id1": "0"}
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
  Set<int> flaggedQuestions = {};

  // THAY ĐỔI LOGIC TẢI DỮ LIỆU CÂU HỎI
  late Future<Map<String, dynamic>> _dataFuture;
  List<ListQuestion> _questions = [];
  List<DictionaryTerm> _dictionary = [];

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadInitialData();
  }

  Future<Map<String, dynamic>> _loadInitialData() async {
    // Chạy song song cả load câu hỏi và load từ điển để tối ưu tốc độ
    final results = await Future.wait([
      _loadQuestions(),
      _dictController.getAllTerms(), // Giả định bạn có hàm này trong controller
    ]);

    return {
      'questions': results[0] as List<ListQuestion>,
      'dictionary': results[1] as List<DictionaryTerm>,
    };
  }

  // Logic tải câu hỏi từ sub-collection listquestion
  Future<List<ListQuestion>> _loadQuestions() async {
    final exam = await _examController.getExamDetails(
      courseId: widget.courseId,
      examId: widget.examId,
    );
    if (exam == null || exam.questions.isEmpty) return [];

    // Lấy nội dung chi tiết dựa trên ID trong mảng questions của Exam
    return await _examController.getQuestionsByIds(
      courseId: widget.courseId,
      questionIds: exam.questions.keys.toList(),
    );
  }

  void _goToNextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    }
  }

  void _goToPreviousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: AppColor.buttonprimaryCol,
              ),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const Scaffold(
            body: Center(
              child: Text(
                "Lỗi tải kết quả bài thi hoặc không tìm thấy câu hỏi.",
              ),
            ),
          );
        }

        _questions = snapshot.data!['questions'];
        _dictionary = snapshot.data!['dictionary'];

        return _buildReviewContent(context);
      },
    );
  }

  Widget _buildNotSelectedWarning(int? userSelectedIndex) {
    // Nếu người dùng không chọn (null), hiển thị thông báo
    if (userSelectedIndex == null) {
      return Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(vertical: 10.h),
        padding: EdgeInsets.all(12.h),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.orange.shade300),
        ),
        child: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange.shade700,
              size: 20,
            ),
            SizedBox(width: 10.w),
            Text(
              "Bạn chưa chọn đáp án cho câu hỏi này.",
              style: TextStyle(
                color: Colors.orange.shade800,
                fontWeight: FontWeight.w600,
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink(); // Nếu đã chọn thì không hiện gì cả
  }

  Widget _buildReviewContent(BuildContext context) {
    if (_questions.isEmpty) return const SizedBox();

    final currentQuestion = _questions[_currentQuestionIndex];

    // Lấy đáp án người dùng đã chọn dựa trên ID câu hỏi
    final String? selectedIndexStr = widget.userAnswers[currentQuestion.id];
    final int? userSelectedIndex = selectedIndexStr != null
        ? int.tryParse(selectedIndexStr)
        : null;

    return Scaffold(
      backgroundColor: const Color(0xffD9D9D9),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 80,
        backgroundColor: AppColor.buttonprimaryCol,
        elevation: 4,
        centerTitle: true, // Giúp tiêu đề "Câu X" luôn nằm chính giữa
        // Phần nút quay lại
        leading: IconButton(
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
          icon: Image.asset(AppIcons.imgBack),
        ),

        // Phần hiển thị số câu (đếm từ 1)
        // Bạn hãy thay 'index' bằng biến vị trí câu hỏi hiện tại trong code của bạn
        title: Text(
          "Câu ${_currentQuestionIndex + 1}",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),

        // Phần nút kiểm tra bên phải
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: InkWell(
              onTap: () {
                final remoteConfig = ref.read(remoteConfigProvider);
                final String explanation =
                    currentQuestion.explanation ??
                    'Chưa có giải thích chi tiết.';

                void action() {
                  showExplanationModal(
                    context,
                    explanation,
                    youtubeUrl: currentQuestion.youtubeUrl,
                    dictionary: _dictionary,
                  );
                }

                if (!remoteConfig.showAd) {
                  action();
                  return;
                }

                try {
                  // 1. Lấy chuỗi JSON từ Remote Config (Key: video_list)
                  final String rawJson =
                      remoteConfig.videoUrl; // Đảm bảo đúng tên key bạn đặt

                  // 2. Parse chuỗi thành List
                  List<dynamic> videoPaths = jsonDecode(rawJson);

                  if (videoPaths.isNotEmpty) {
                    // 3. Random bốc 1 path
                    String selectedPath =
                        videoPaths[Random().nextInt(videoPaths.length)]
                            .toString();

                    showTikTokAd(
                      context,
                      selectedPath.trim(), // Truyền path xịn vào đây
                      remoteConfig.openUrl,
                      action,
                    );
                  } else {
                    action();
                  }
                } catch (e) {
                  debugPrint("Lỗi Parse JSON: $e");
                  action(); // Có lỗi thì cho qua xem giải thích luôn cho lành
                }
              },
              child: Image.asset(AppIcons.imgCheck),
            ),
          ),
        ],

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
                      _buildNotSelectedWarning(userSelectedIndex),

                      // GIỮ NGUYÊN UI BOX CÂU HỎI
                      Container(
                        constraints: BoxConstraints(minHeight: 150.h),
                        width: double.infinity,
                        padding: EdgeInsets.all(20.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: const [
                            BoxShadow(
                              blurRadius: 6,
                              color: Colors.black38,
                              offset: Offset(0, 8),
                              spreadRadius: 0,
                            ),
                          ],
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

                      // HIỂN THỊ KẾT QUẢ DỰA TRÊN INDEX TRONG answers
                      ...List.generate(currentQuestion.answers.length, (index) {
                        final String label = String.fromCharCode(
                          65 + index,
                        ); // A, B, C...
                        final String content =
                            "$label. ${currentQuestion.answers[index]}";

                        return _buildReviewAnswerBox(
                          index: index,
                          answer: content,
                          userSelectedIndex: userSelectedIndex,
                          correctIndex: currentQuestion.correctIndex,
                        );
                      }).toList(),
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
                  color: _currentQuestionIndex > 0
                      ? AppColor.primaryBlue
                      : Colors.grey,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: _currentQuestionIndex > 0
                      ? _goToPreviousQuestion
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
                  // BIẾN ĐỔI: Chuyển index sang nhãn A, B để BottomSheet tô màu
                  final List<String?> mappedAnswers = _questions.map((q) {
                    final idxStr = widget.userAnswers[q.id];
                    if (idxStr == null) return null;
                    return String.fromCharCode(65 + int.parse(idxStr));
                  }).toList();

                  showListAnswerBottomSheet(
                    context,
                    questions: _questions, // Truyền cả danh sách Model
                    userAnswers: widget.userAnswers, // Truyền Map dữ liệu gốc
                    currentQuestionIndex: _currentQuestionIndex,
                    flaggedQuestions: flaggedQuestions,
                    isReview: true, // Chế độ đang làm bài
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
                  color: _currentQuestionIndex < _questions.length - 1
                      ? AppColor.primaryBlue
                      : Colors.grey,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: _currentQuestionIndex < _questions.length - 1
                      ? _goToNextQuestion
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
    );
  }

  // GIỮ NGUYÊN UI BOX ĐÁP ÁN
  Widget _buildReviewAnswerBox({
    required int index,
    required String answer,
    required int? userSelectedIndex,
    required int correctIndex,
  }) {
    final bool isUserSelected = userSelectedIndex == index;
    final bool isCorrectAnswer = correctIndex == index;

    Color containerColor;
    if (isCorrectAnswer) {
      containerColor = Colors.green.shade100;
    } else if (isUserSelected && !isCorrectAnswer) {
      containerColor = Colors.red.shade100;
    } else {
      containerColor = Colors.white;
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: containerColor,
          borderRadius: BorderRadius.circular(20),
          border: isCorrectAnswer
              ? Border.all(color: Colors.green, width: 2)
              : (isUserSelected
                    ? Border.all(color: Colors.red, width: 2)
                    : null),
          boxShadow: const [
            BoxShadow(
              blurRadius: 8,
              color: Colors.black38,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(15.0.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  answer,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18.sp,
                    fontWeight: isUserSelected || isCorrectAnswer
                        ? FontWeight.w700
                        : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
