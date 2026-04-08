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
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/gestures.dart';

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
  DateTime? _lastAdTime; // Lưu thời gian hiển thị quảng cáo gần nhất trong session này

  late Future<Map<String, dynamic>> _dataFuture;
  List<ListQuestion> _questions = [];
  List<DictionaryTerm> _dictionary = [];

  final PageController _pageController = PageController(); // lướt trang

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

  // void _goToNextQuestion() {
  //   if (_currentQuestionIndex < _questions.length - 1) {
  //     setState(() {
  //       _currentQuestionIndex++;
  //       _showExplanation = false;
  //     });
  //   }
  // }

  // void _goToPreviousQuestion() {
  //   if (_currentQuestionIndex > 0) {
  //     setState(() {
  //       _currentQuestionIndex--;
  //       _showExplanation = false;
  //     });
  //   }
  // }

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

    // Lần click đầu tiên hoặc đã qua 5 phút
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
          _lastAdTime = DateTime.now(); // Cập nhật thời gian xem quảng cáo
        } else {
          action();
        }
      } catch (e) {
        action(); 
      }
    } else {
      action(); // Bỏ qua quảng cáo nếu chưa đủ 5 phút
    }
  }

  // Hàm băm chuỗi bằng Regex
  List<InlineSpan> _parseExplanation(String text, BuildContext context) {
    List<InlineSpan> spans = [];

    // Regex mới: \s*-\s* giúp bắt được dấu gạch ngang dù có khoảng trắng hay không
    final RegExp exp = RegExp(r"\{\{(.*?)\s*-\s*(.*?)\}\}");

    int lastIndex = 0;

    for (final Match match in exp.allMatches(text)) {
      // 1. Text trước ngoặc
      if (match.start > lastIndex) {
        spans.add(TextSpan(
          text: text.substring(lastIndex, match.start),
          style: const TextStyle(color: Colors.black87, fontSize: 14, height: 1.5),
        ));
      }

      // Group 1 là phần tên, Group 2 là ID
      // .trim() để loại bỏ khoảng trắng thừa nếu có
      final String displayTitle = (match.group(1) ?? "").trim();
      final String dictId = (match.group(2) ?? "").trim();

      // 2. Phần Link xanh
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

    // 3. Text còn lại
    if (lastIndex < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastIndex),
        style: const TextStyle(color: Colors.black87, fontSize: 14, height: 1.5),
      ));
    }

    return spans;
  }

  void _showDictionaryDetail(String id) {
    // Tìm thuật ngữ trong list _dictionary đã có sẵn
    final term = _dictionary.firstWhere(
          (e) => e.id == id,
      orElse: () => DictionaryTerm(id: '', term: 'Không tìm thấy', definition: 'Dữ liệu thuật ngữ này chưa được cập nhật.'),
    );

    // Hiển thị BottomSheet hoặc Dialog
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
    // final currentQuestion = _questions[_currentQuestionIndex];
    // final String? selectedIndexStr = widget.userAnswers[currentQuestion.id];
    // final int? userSelectedIndex = selectedIndexStr != null ? int.tryParse(selectedIndexStr) : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20)),
        title: const Text("Chi tiết bài làm", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: SafeArea(
        child: PageView.builder(
          controller: _pageController,
          itemCount: _questions.length,
          onPageChanged: (index) {
            setState(() {
              _currentQuestionIndex = index;
              _showExplanation = false; // Tự động đóng phần giải thích khi sang câu khác
            });
          },
          itemBuilder: (context, index) {
            final question = _questions[index];
            final String? selectedIndexStr = widget.userAnswers[question.id];
            final int? userSelectedIndex = selectedIndexStr != null ? int.tryParse(selectedIndexStr) : null;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Câu hỏi ${index + 1} :", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      GestureDetector(
                        // Truyền đúng biến question của trang hiện tại
                        onTap: () => _onLightbulbTapped(question),
                        child: Icon(_showExplanation ? Icons.highlight_off : Icons.lightbulb_outline, color: Colors.orange, size: 28),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity, padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
                    child: Text(question.content, style: const TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w600)),
                  ),
                  if (userSelectedIndex == null)
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.orange),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.warning_amber_rounded, color: Colors.orange),
                          SizedBox(width: 8),
                          Text(
                            "Bạn chưa chọn đáp án cho câu này",
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.w600,
                            ),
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
                    return _buildAnswerBox(
                      index: ansIndex, label: String.fromCharCode(65 + ansIndex), answer: question.answers[ansIndex],
                      userSelectedIndex: userSelectedIndex, correctIndex: question.correctIndex,
                    );
                  }),
                ],
              ),
            );
          },
        ),
        // child: SingleChildScrollView(
        //   padding: const EdgeInsets.all(20),
        //   child: Column(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     children: [
        //       Row(
        //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //         children: [
        //           Text("Câu hỏi ${_currentQuestionIndex + 1} :", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        //           GestureDetector(
        //             onTap: () => _onLightbulbTapped(currentQuestion),
        //             child: Icon(_showExplanation ? Icons.highlight_off : Icons.lightbulb_outline, color: Colors.orange, size: 28),
        //           ),
        //         ],
        //       ),
        //       const SizedBox(height: 16),
        //       Container(
        //         width: double.infinity, padding: const EdgeInsets.all(20),
        //         decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
        //         child: Text(currentQuestion.content, style: const TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w600)),
        //       ),
        //       if (userSelectedIndex == null)
        //         Container(
        //           margin: const EdgeInsets.only(top: 12),
        //           padding: const EdgeInsets.all(12),
        //           decoration: BoxDecoration(
        //             color: Colors.orange.shade50,
        //             borderRadius: BorderRadius.circular(10),
        //             border: Border.all(color: Colors.orange),
        //           ),
        //           child: Row(
        //             children: const [
        //               Icon(Icons.warning_amber_rounded, color: Colors.orange),
        //               SizedBox(width: 8),
        //               Text(
        //                 "Bạn chưa chọn đáp án cho câu này",
        //                 style: TextStyle(
        //                   color: Colors.orange,
        //                   fontWeight: FontWeight.w600,
        //                 ),
        //               ),
        //             ],
        //           ),
        //         ),
        //       if (_showExplanation)
        //         Container(
        //           margin: const EdgeInsets.only(top: 16), padding: const EdgeInsets.all(16),
        //           decoration: BoxDecoration(color: explanationYellow, border: Border.all(color: explanationBorder, width: 1.5), borderRadius: BorderRadius.circular(12)),
        //           child: Text(currentQuestion.explanation ?? 'Chưa có giải thích.', style: const TextStyle(fontSize: 14, height: 1.5)),
        //         ),
        //       const SizedBox(height: 24),
        //       ...List.generate(currentQuestion.answers.length, (index) {
        //         return _buildAnswerBox(
        //           index: index, label: String.fromCharCode(65 + index), answer: currentQuestion.answers[index],
        //           userSelectedIndex: userSelectedIndex, correctIndex: currentQuestion.correctIndex,
        //         );
        //       }),
        //     ],
        //   ),
        // ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey.shade200))),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // _navBtn("Prev", Icons.arrow_back_ios_new_rounded, _currentQuestionIndex > 0 ? _goToPreviousQuestion : null),
              _navBtn(
                "Prev",
                Icons.arrow_back_ios_new_rounded,
                /* CŨ: _currentQuestionIndex > 0 ? _goToPreviousQuestion : null */
                // THÊM MỚI: Dùng PageController
                _currentQuestionIndex > 0 ? () {
                  _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                } : null,
              ),
              Row(
                children: [
                  // NÚT LIST: Gọi hàm showListAnswerBottomSheet
                  _circleNavButton(Icons.list_rounded, () {
                    showListAnswerBottomSheet(
                      context,
                      questions: _questions,
                      userAnswers: widget.userAnswers,
                      currentQuestionIndex: _currentQuestionIndex,
                      bookmarkedQuestions: {}, // Truyền Set rỗng vì Review không cần bookmark
                      isReview: true,        // Bật chế độ Review để hiện màu Đúng/Sai
                      hideBookmark: true,   // Ẩn nút Bookmark
                      onJumpToQuestion: (index) {
                        // setState(() {
                        //   _currentQuestionIndex = index;
                        //   _showExplanation = false;
                        // });
                        _pageController.jumpToPage(index);
                        setState(() => _showExplanation = false);
                      },
                      onToggleBookmark: (qId) {
                        // Để trống vì không cần xử lý bookmark trong trang Review
                      },
                    );
                  }),
                ],
              ),
              // _navBtn("Next", Icons.arrow_forward_ios_rounded, _currentQuestionIndex < _questions.length - 1 ? _goToNextQuestion : null, isNext: true),
              _navBtn(
                "Next",
                Icons.arrow_forward_ios_rounded,
                /* CŨ: _currentQuestionIndex < _questions.length - 1 ? _goToNextQuestion : null, */
                // THÊM MỚI: Dùng PageController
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