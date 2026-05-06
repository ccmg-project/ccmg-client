import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../logic/localization/providers/locale_provider.dart';

class AppTranslation {
  static const Map<String, Map<String, String>> _translations = {
    'vi': {
      'account': 'Tài khoản',
      'update_info': 'Cập nhật thông tin',
      'language': 'Ngôn ngữ',
      'terms': 'Điều khoản sử dụng',
      'customer_care': 'Chăm sóc khách hàng',
      'invite_friends': 'Mời bạn bè',
      'feedback': 'Đóng góp ý kiến',
      'quick_guide': 'Hướng dẫn nhanh',
      'settings': 'Cài đặt',
      'home': 'Trang chủ',
      'courses': 'Chuyên đề',
      'multiple_choice': 'Trắc nghiệm',
      'essay': 'Tự luận',
      'logout': 'Đăng xuất',
      'search_hint': 'Tìm kiếm...',
      'total_exams': 'Tổng số bộ đề',
      'completed': 'Đã hoàn thành',
      'back': 'Quay lại',
      'continue': 'Tiếp tục',
      'finish': 'Hoàn thành',
      'step': 'Bước',
      'of': 'trên',
      'exam_title': 'Bộ đề tổng hợp',
      'essay_title': 'Ôn thi Tự luận',
      'all_exams': 'Tất cả đề kiểm tra',
      'no_exams_found': 'Không tìm thấy đề thi',
      'search_exam_hint': 'Tìm kiếm đề thi của bạn...',
      'flashcard': 'Flashcard',
      'dictionary': 'Từ điển BĐS',
      'exam_history': 'Lịch sử làm bài',
      'version': 'Phiên bản',
      'welcome': 'Chào',
      'home_subtitle': 'Bạn muốn học gì vào hôm nay? Hãy xem ở phía dưới',
      'my_courses_title': 'Khóa Học Của Tôi',
      'view_more': 'Xem Thêm',
      'no_data': 'Không có dữ liệu cho mục này.',
      'notification_title': 'Thông báo',
      'dev_mode_msg': 'Tính năng này hiện đang trong quá trình phát triển và kiểm thử hệ thống. Vui lòng quay lại sau!',
      'understand_btn': 'Tôi đã hiểu',
      'history': 'Lịch sử',
      'support': 'Hỗ trợ',
      'wrong_sentences': 'Câu sai',
      'bookmarks': 'Đánh dấu',
    },
    'en': {
      'account': 'Account',
      'update_info': 'Update Profile',
      'language': 'Language',
      'terms': 'Terms of Use',
      'customer_care': 'Customer Care',
      'invite_friends': 'Invite Friends',
      'feedback': 'Feedback',
      'quick_guide': 'Quick Guide',
      'settings': 'Settings',
      'home': 'Home',
      'courses': 'Courses',
      'multiple_choice': 'Quiz',
      'essay': 'Essay',
      'logout': 'Logout',
      'search_hint': 'Search...',
      'total_exams': 'Total Exams',
      'completed': 'Completed',
      'back': 'Back',
      'continue': 'Continue',
      'finish': 'Finish',
      'step': 'Step',
      'of': 'of',
      'exam_title': 'General Exam Set',
      'essay_title': 'Essay Exam Prep',
      'all_exams': 'All Exams',
      'no_exams_found': 'No exams found',
      'search_exam_hint': 'Search for your exams...',
      'flashcard': 'Flashcard',
      'dictionary': 'RE Dictionary',
      'exam_history': 'Exam History',
      'version': 'Version',
      'welcome': 'Hi',
      'home_subtitle': 'What would you like to learn today? Check below',
      'my_courses_title': 'My Courses',
      'view_more': 'View More',
      'no_data': 'No data available for this section.',
      'notification_title': 'Notification',
      'dev_mode_msg': 'This feature is currently under development and testing. Please come back later!',
      'understand_btn': 'I understand',
      'history': 'History',
      'support': 'Support',
      'wrong_sentences': 'Mistakes',
      'bookmarks': 'Bookmarks',
    }
  };

  static String translate(String key, String locale) {
    return _translations[locale]?[key] ?? key;
  }
}

extension TranslationExtension on String {
  String tr(WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return AppTranslation.translate(this, locale);
  }
}
