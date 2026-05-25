import 'package:flutter/material.dart';
import '../../presentation/pages/main_screen/essay/essay_page.dart';
import '../../presentation/pages/main_screen/essay/essay_detail.dart';
import '../../logic/essay/domain/entities/essay_entity.dart';

import '../../presentation/pages/main_screen/exam/total_exam_page.dart';
import '../../presentation/pages/main_screen/exam/detail_exam_page.dart';
import '../../presentation/pages/main_screen/exam/inside_exam_page.dart';
import '../../presentation/pages/main_screen/exam/review_exam_page.dart';
import '../../presentation/pages/main_screen/exam/examhistory_page.dart';

// New UI & Feature Routes
import '../../presentation/pages/main_screen/home/registration_form_page.dart';
import '../../presentation/pages/main_screen/comingsoon/coming_soon_page.dart';
import '../../presentation/pages/main_screen/menu_drawer/exam_history/all_exam_history.dart';
import '../../presentation/pages/main_screen/profile/helpcenter/helpcenter.dart';
import '../../presentation/pages/main_screen/wrong_question/wrong_question_page.dart';
import '../../presentation/pages/main_screen/bookmark/bookmark_question_page.dart';
import '../../presentation/pages/main_screen/courses/course_detail_page.dart';

class RouteName {
  static const String essayPage = '/essay';
  static const String essayDetail = '/essay-detail';
  
  // Exam Routes
  static const String totalExam = '/total-exam';
  static const String detailExam = '/detail-exam';
  static const String insideExam = '/inside-exam';
  static const String reviewExam = '/review-exam';
  static const String examHistory = '/exam-history';
  
  // Home Related Routes
  static const String registrationForm = '/registration-form';
  static const String comingSoon = '/coming-soon';
  static const String totalHistory = '/total-history';
  static const String helpCenter = '/help-center';
  static const String wrongQuestion = '/wrong-question';
  static const String bookmarkQuestion = '/bookmark-question';
  static const String courseDetail = '/course-detail';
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
        
      // Home Features
      case RouteName.registrationForm:
        return MaterialPageRoute(
          builder: (_) => const RegistrationFormPage(),
          settings: settings,
        );
      case RouteName.comingSoon:
        return MaterialPageRoute(
          builder: (_) => const ComingSoonPage(),
          settings: settings,
        );
      case RouteName.totalHistory:
        return MaterialPageRoute(
          builder: (_) => const TotalHistoryPage(),
          settings: settings,
        );
      case RouteName.helpCenter:
        return MaterialPageRoute(
          builder: (_) => const HelpCenterPage(),
          settings: settings,
        );
      case RouteName.wrongQuestion:
        return MaterialPageRoute(
          builder: (_) => const WrongQuestionPage(),
          settings: settings,
        );
      case RouteName.bookmarkQuestion:
        return MaterialPageRoute(
          builder: (_) => const BookmarkQuestionPage(),
          settings: settings,
        );
      case RouteName.courseDetail:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => CourseDetailPage(
            courseData: args['courseData'],
            courseIndex: args['courseIndex'] as int,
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
