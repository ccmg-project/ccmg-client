import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'course_models.dart';

class CourseTheoryPage extends StatefulWidget {
  final dynamic courseData;
  final int courseIndex;

  const CourseTheoryPage({Key? key, required this.courseData, required this.courseIndex}) : super(key: key);

  @override
  State<CourseTheoryPage> createState() => _CourseTheoryPageState();
}

class _CourseTheoryPageState extends State<CourseTheoryPage> {
  CourseContentData? _contentData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCourseContent();
  }

  Future<void> _loadCourseContent() async {
    try {
      final String response = await rootBundle.loadString('assets/data/courseContents.json');
      final List<dynamic> dataList = await json.decode(response);

      // Map theo ID chuyên đề. Nếu mock data không đủ, sẽ mặc định lấy [0] để không bị crash
      final contentJson = dataList.firstWhere((element) => element['courseIndex'] == widget.courseIndex, orElse: () => dataList[0]);

      setState(() {
        _contentData = CourseContentData.fromJson(contentJson);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.appBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColor.textPrimary), onPressed: () => Navigator.pop(context)),
        centerTitle: true,
        title: Text('Chuyên đề ${widget.courseIndex + 1}', style: const TextStyle(color: AppColor.textPrimary, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: Column(
        children: [
          // Header
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(widget.courseData['thumbnail'] ?? ''),
                  fit: BoxFit.cover,
                )
            ),
            child: Container(
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withOpacity(0.9), Colors.transparent],
                  )
              ),
              padding: const EdgeInsets.all(16),
              alignment: Alignment.bottomLeft,
              child: Text(
                widget.courseData['title'] ?? '',
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : (_contentData == null || _contentData!.sections.isEmpty)
                ? const Center(child: Text("Nội dung đang được cập nhật..."))
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _contentData!.sections.length,
              itemBuilder: (context, index) {
                final section = _contentData!.sections[index];
                return _buildSection(section);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(CourseSection section) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bảng A, B, C màu nền
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColor.infoBlueBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColor.primaryVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(section.label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  section.title,
                  style: const TextStyle(color: AppColor.textPrimary, fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ],
          ),
        ),

        // Các Điều (Subsections)
        ...section.subsections.map((sub) => _buildSubsection(sub)).toList(),
        const SizedBox(height: 24), // Cách nhau giữa các phần lớn
      ],
    );
  }

  Widget _buildSubsection(CourseSubsection subsection) {
    // Biến đếm liên tục cho ordered-list (1, 2, 3...)
    int currentOrderedIndex = 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.border),
      ),
      child: ExpansionTile(
        title: Text(
          subsection.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColor.textPrimary),
        ),
        iconColor: AppColor.textSecondary,
        collapsedIconColor: AppColor.textSecondary,
        shape: const Border(),
        childrenPadding: const EdgeInsets.all(16),
        children: subsection.content.map((item) {

          // Xử lý Paragraph bình thường
          if (item.type == 'paragraph') {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(item.text ?? '', style: const TextStyle(color: AppColor.textSecondary, fontSize: 14, height: 1.5)),
            );
          }

          // Xử lý các loại List
          else if ((item.type == 'list' || item.type == 'ordered-list' || item.type == 'alpha-list') && item.items != null) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(item.items!.length, (indexInList) {
                String prefix = "• ";

                // Định dạng (1. 2. 3.) đếm nối tiếp
                if (item.type == 'ordered-list') {
                  prefix = "$currentOrderedIndex. ";
                  currentOrderedIndex++;
                }
                // Định dạng (a) b) c)) reset theo cụm
                else if (item.type == 'alpha-list') {
                  prefix = "${String.fromCharCode(97 + indexInList)}) ";
                }

                return Padding(
                  padding: EdgeInsets.only(
                      bottom: 12,
                      // Nếu là a, b, c thì thụt lề vào trong cho giống sách luật
                      left: item.type == 'alpha-list' ? 16.0 : 8.0
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(prefix, style: const TextStyle(color: AppColor.textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
                      Expanded(
                          child: Text(
                              item.items![indexInList],
                              style: const TextStyle(color: AppColor.textSecondary, fontSize: 14, height: 1.5)
                          )
                      ),
                    ],
                  ),
                );
              }),
            );
          }
          return const SizedBox.shrink();
        }).toList(),
      ),
    );
  }
}
