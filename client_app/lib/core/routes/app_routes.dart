import 'package:flutter/material.dart';
import '../../presentation/pages/main_screen/essay/essay_page.dart';
import '../../presentation/pages/main_screen/essay/essay_detail.dart';
import '../../logic/essay/domain/entities/essay_entity.dart';

class RouteName {
  static const String essayPage = '/essay';
  static const String essayDetail = '/essay-detail';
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
            essayList: args['essayList'] as List<EssayPrompt>,
            initialIndex: args['initialIndex'] as int,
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
