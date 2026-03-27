import 'package:client_app/presentation/atoms/button/custom_button.dart';
import 'package:client_app/presentation/molecules/custom_tabbar.dart';
import 'package:client_app/presentation/molecules/tab_item.dart';
import 'package:client_app/presentation/organisms/app_bottom_navigation.dart';
import 'package:client_app/presentation/molecules/app_tabbar.dart';
import 'package:client_app/presentation/organisms/exam/examcard.dart';
import 'package:client_app/presentation/organisms/exam/questioncard.dart';
import 'package:flutter/material.dart';

import 'presentation/atoms/assets/app_vectors.dart';

class ExamCardPreviewPage extends StatefulWidget {
  const ExamCardPreviewPage({super.key});

  @override
  State<ExamCardPreviewPage> createState() => _ExamCardPreviewPageState();
}

class _ExamCardPreviewPageState extends State<ExamCardPreviewPage> {
  int _currentIndex = 0;
  String activeTab = "all";

  final List<AppBottomNavItem> _navItems = const [
    AppBottomNavItem(
      title: 'Trang chủ',
      svgPath: AppVector.iconHome,
    ), // Thay bằng path thật của bạn
    AppBottomNavItem(title: 'Bài học', svgPath: AppVector.iconCourses),
    AppBottomNavItem(title: 'Kiểm tra', svgPath: AppVector.iconExam),
    AppBottomNavItem(title: 'Tự luận', svgPath: AppVector.iconEssay),
    AppBottomNavItem(title: 'Tài khoản', svgPath: AppVector.iconProfile),
  ];
  final List<Map<String, dynamic>> mockQuestions = [
    {
      "id": "q1",
      "number": 1,
      "content": "Người môi giới bất động sản có quyền hưởng thù lao khi nào?",
    },
    {
      "id": "q2",
      "number": 2,
      "content":
          "Chứng chỉ hành nghề môi giới bất động sản có thời hạn bao nhiêu năm?",
    },
  ];

  final List<TabItemModel> tabs = [
    TabItemModel(key: "all", label: "Tất cả"),
    TabItemModel(key: "done", label: "Đã làm"),
    TabItemModel(key: "pending", label: "Chưa làm"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 100),
            AppTabbar(
              items: const [
                "Khối cơ bản",
                "Khối chuyên nghiệp",
              ], // Dùng String trực tiếp cho nhẹ
              selectedIndex: _currentIndex,
              onSelected: (index) {
                setState(() {
                  _currentIndex = index;
                });
                // Chỗ này bạn có thể gọi API hoặc lọc dữ liệu theo index
              },
            ),
            CustomTabBar(
              tabs: tabs,
              activeTab: activeTab,
              onTabChange: (key) {
                setState(() {
                  activeTab = key;
                });
              },
            ),

            // 🔽 Nội dung bên dưới đổi theo tab
            Expanded(
              child: _buildContent(),
            ),
            ExamCard(
              title: "Math Exam",
              index: 1,
              isCompleted: true,
              onClick: () {},
              questionCount: 20,
              durationMinutes: 30,
            ),
            SizedBox(height: 50),
            CustomButton(label: 'Bấm'),
            SizedBox(height: 50),
            QuestionCard(
              questionNumber: mockQuestions[0]['number'],
              content: mockQuestions[1]['content'],
            ),
            SizedBox(height: 50),
            const SizedBox(height: 200),
            AppBottomNavigation(
              currentIndex: _currentIndex,
              items: _navItems, // Truyền List Object vào đây
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildContent() {
    switch (activeTab) {
      case "done":
        return const Text("Đã làm");
      case "pending":
        return const Text("Chưa làm");
      default:
        return const Text("Tất cả");
    }
  }
}
