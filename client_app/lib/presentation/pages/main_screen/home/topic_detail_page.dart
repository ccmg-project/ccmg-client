import 'package:client_app/controllers/course.controller.dart';
import 'package:client_app/logic/controllers/course.controller.dart';
import 'package:client_app/logic/models/topic.model.dart' show Topic;
import 'package:client_app/models/topic.model.dart';
import 'package:flutter/material.dart';

class TopicDetailPage extends StatefulWidget {
  final String topicId;
  final String topicName;
  final String courseId;

  const TopicDetailPage({
    super.key,
    required this.topicId,
    required this.topicName,
    required this.courseId,
  });

  @override
  State<TopicDetailPage> createState() => _TopicDetailPageState();
}

class _TopicDetailPageState extends State<TopicDetailPage> {
  final CourseController _courseController = CourseController();

  List<MapEntry<String, dynamic>> _docEntries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTopicData();
  }

  Future<void> _loadTopicData() async {
    try {
      final Topic? topic = await _courseController.getTopicDocument(
        courseId: widget.courseId,
        topicId: widget.topicId,
      );

      if (!mounted) return;

      setState(() {
        if (topic != null && topic.doc != null) {
          _docEntries = topic.doc.entries.toList();
        }
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Lỗi tải Topic: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatContent(dynamic value) {
    if (value == null) return "Không có dữ liệu";

    if (value is List) {
      return value.join("\n• ");
    }

    if (value is Map) {
      return value.entries
          .map((e) => "${e.key}: ${e.value}")
          .join("\n");
    }

    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.topicName,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blueAccent,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _docEntries.isEmpty
                ? const Center(
                    child: Text("Không có nội dung cho chủ đề này."),
                  )
                : Container(
                    color: const Color(0xffE2E6EA),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _docEntries.length,
                      itemBuilder: (context, index) {
                        final entry = _docEntries[index];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  _formatContent(entry.value),
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.grey.shade700,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
      ),
    );
  }
}