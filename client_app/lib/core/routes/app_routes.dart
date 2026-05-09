import 'package:flutter/material.dart';
import '../../presentation/pages/main_screen/essay/essay_page.dart';
import '../../presentation/pages/main_screen/essay/essay_detail.dart';
import '../../logic/essay/domain/entities/essay_entity.dart';

import '../../presentation/pages/main_screen/exam/total_exam_page.dart';
import '../../presentation/pages/main_screen/exam/detail_exam_page.dart';
import '../../presentation/pages/main_screen/exam/inside_exam_page.dart';
import '../../presentation/pages/main_screen/exam/review_exam_page.dart';
import '../../presentation/pages/main_screen/exam/examhistory_page.dart';

class RouteName {
  static const String essayPage = '/essay';
  static const String essayDetail = '/essay-detail';
  
  // Exam Routes
  static const String totalExam = '/total-exam';
  static const String detailExam = '/detail-exam';
  static const String insideExam = '/inside-exam';
  static const String reviewExam = '/review-exam';
  static const String examHistory = '/exam-history';
}

class AppRoutes {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteName.essayPage:
        return MaterialPageRoute(
          builder: (_) => const EssayPage(),
          settings: settings,
        );
      case RouteName.essayDetail:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => EssayDetailPage(
            initialIndex: args['initialIndex'] as int,
          ),
          settings: settings,
        );
      case RouteName.totalExam:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => TotalExamPage(
            examId: args['examId'] as String,
            examName: args['examName'] as String,
            totalQuestions: args['totalQuestions'] as int,
            correctAnswers: args['correctAnswers'] as int,
            durationMinutes: args['durationMinutes'] as int,
            actualTimeSaved: args['actualTimeSaved'] as int,
            userAnswers: args['userAnswers'] as Map<String, String?>,
            questionOrder: args['questionOrder'] as List<String>,
          ),
          settings: settings,
        );
      case RouteName.detailExam:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => DetailExamPage(
            examId: args['examId'] as String,
            examName: args['examName'] as String,
          ),
          settings: settings,
        );
      case RouteName.insideExam:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => InsideExamPage(
            examId: args['examId'] as String,
            examName: args['examName'] as String,
            examDuration: args['examDuration'] as int,
            numberOfQuestions: args['numberOfQuestions'] as int,
            passScore: args['passScore'] as int?,
          ),
          settings: settings,
        );
      case RouteName.reviewExam:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ReviewExamPage(
            examResult: args['examResult'],
            examName: args['examName'] as String,
            examId: args['examId'] as String,
          ),
          settings: settings,
        );
      case RouteName.examHistory:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ExamHistoryPage(
            examId: args['examId'] as String,
            examName: args['examName'] as String,
          ),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
