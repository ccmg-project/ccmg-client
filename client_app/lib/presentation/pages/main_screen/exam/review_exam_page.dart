import 'dart:convert';
import 'dart:math';
import 'package:client_app/config/assets/app_icons.dart';
import 'package:client_app/controllers/dictionary.controller.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/controllers/dictionary.controller.dart';
import 'package:client_app/logic/controllers/exam.controller.dart';
import 'package:client_app/logic/models/dictionary.model.dart';
import 'package:client_app/logic/models/exam_history.model.dart';
import 'package:client_app/logic/models/listquestion.model.dart';
import 'package:client_app/logic/providers/remote_config_provider.dart';
import 'package:client_app/models/dictionary.model.dart';
import 'package:client_app/models/exam_history.model.dart';
import 'package:client_app/models/listquestion.model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:client_app/controllers/exam.controller.dart';
import 'package:client_app/widget/modal/show_modal.dart';
import 'package:client_app/providers/remote_config_provider.dart';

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

  late Future<Map<String, dynamic>> _dataFuture;
  List<ListQuestion> _questions = [];
  List<DictionaryTerm> _dictionary = [];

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
      'questions': results[0],
      'dictionary': results[1],
    };
  }

  Future<List<ListQuestion>> _loadQuestions() async {
    final exam = await _examController.getExamDetails(
      courseId: widget.courseId,
      examId: widget.examId,
    );

    if (exam == null) return [];

    return await _examController.getQuestionsByIds(
      courseId: widget.courseId,
      questionIds: exam.questions.keys.toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: AppColor.buttonprimaryCol,
              ),
            ),
          );
        }

        _questions = snapshot.data!['questions'];
        _dictionary = snapshot.data!['dictionary'];

        return _body(context);
      },
    );
  }

  Widget _body(BuildContext context) {
    final q = _questions[_currentQuestionIndex];

    final selectedStr = widget.userAnswers[q.id];
    final selected =
        selectedStr != null ? int.tryParse(selectedStr) : null;

    return Scaffold(
      backgroundColor: AppColor.background,
      appBar: AppBar(
        backgroundColor: AppColor.buttonprimaryCol,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Image.asset(AppIcons.imgBack),
        ),
        title: Text("Câu ${_currentQuestionIndex + 1}"),
        actions: [
          IconButton(
            onPressed: () {
              final remote = ref.read(remoteConfigProvider);

              void showExplain() {
                showExplanationModal(
                  context,
                  q.explanation ?? "",
                  youtubeUrl: q.youtubeUrl,
                  dictionary: _dictionary,
                );
              }

              if (!remote.showAd) {
                showExplain();
                return;
              }

              try {
                final list = jsonDecode(remote.videoUrl);

                if (list is List && list.isNotEmpty) {
                  final random =
                      list[Random().nextInt(list.length)].toString();

                  showTikTokAd(
                    context,
                    random,
                    remote.openUrl,
                    showExplain,
                  );
                } else {
                  showExplain();
                }
              } catch (_) {
                showExplain();
              }
            },
            icon: Image.asset(AppIcons.imgCheck),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(q.content),
            ),
            const SizedBox(height: 20),

            ...List.generate(q.answers.length, (i) {
              final isCorrect = i == q.correctIndex;
              final isUser = i == selected;

              Color bg = Colors.white;
              if (isCorrect) bg = Colors.green.shade100;
              if (isUser && !isCorrect) bg = Colors.red.shade100;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text("${String.fromCharCode(65 + i)}. ${q.answers[i]}"),
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: _currentQuestionIndex > 0
                  ? () => setState(() => _currentQuestionIndex--)
                  : null,
              icon: const Icon(Icons.arrow_back),
            ),
            IconButton(
              onPressed: _currentQuestionIndex < _questions.length - 1
                  ? () => setState(() => _currentQuestionIndex++)
                  : null,
              icon: const Icon(Icons.arrow_forward),
            ),
          ],
        ),
      ),
    );
  }
}