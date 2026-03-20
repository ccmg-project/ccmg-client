import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/models/lesson.model.dart';
import 'package:client_app/logic/models/topic.model.dart';
import 'package:client_app/models/topic.model.dart';
import 'package:client_app/models/lesson.model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class LessonDetailPage extends StatelessWidget {
  final String courseId;
  final String courseName;
  final Topic topic;
  final Lesson lesson;

  const LessonDetailPage({
    super.key,
    required this.courseId,
    required this.courseName,
    required this.topic,
    required this.lesson,
  });

  Future<void> _launchVideo(BuildContext context, String? url) async {
    if (url == null || url.isEmpty) return;

    final uri = Uri.parse(url);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Không mở được video")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarIconBrightness: Brightness.dark,
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lesson.name,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              topic.name,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ================= VIDEO =================
              if (lesson.videoUrl != null &&
                  lesson.videoUrl!.isNotEmpty) ...[
                GestureDetector(
                  onTap: () =>
                      _launchVideo(context, lesson.videoUrl),
                  child: Container(
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.black,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (lesson.imageUrl != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              lesson.imageUrl!,
                              width: double.infinity,
                              height: 200,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.video_library,
                                      color: Colors.white, size: 60),
                            ),
                          ),
                        const Icon(Icons.play_circle_fill,
                            color: Colors.white, size: 60),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ]

              // ================= IMAGE =================
              else if (lesson.imageUrl != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    lesson.imageUrl!,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // ================= TITLE =================
              Text(
                lesson.name,
                style: TextStyle(
                  color: AppColor.buttonprimaryCol,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 20),

              // ================= INTRO =================
              if (lesson.introduction?.isNotEmpty == true)
                _buildSection(
                  title: "Giới thiệu",
                  icon: Icons.lightbulb_outline,
                  color: AppColor.buttonprimaryCol,
                  content: lesson.introduction!,
                ),

              // ================= DESCRIPTION =================
              if (lesson.description?.isNotEmpty == true)
                _buildSection(
                  title: "Mô tả",
                  icon: Icons.description_outlined,
                  color: Colors.blue,
                  content: lesson.description!,
                ),

              // ================= CONTENT =================
              _buildSection(
                title: "Nội dung",
                icon: Icons.article_outlined,
                color: Colors.black,
                content: lesson.content,
              ),

              const SizedBox(height: 20),

              // ================= NOTE =================
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColor.buttonprimaryCol.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.info_outline),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Hãy đọc kỹ nội dung để nắm chắc kiến thức.",
                        style: TextStyle(fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= SECTION UI =================
  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color color,
    required String content,
  }) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: color.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                content,
                style: const TextStyle(height: 1.6),
              ),
            ],
          ),
        ),
      ],
    );
  }
}