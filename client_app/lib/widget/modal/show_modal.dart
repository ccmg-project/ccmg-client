import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:client_app/config/assets/app_icons.dart';
import 'package:client_app/config/assets/app_vectors.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import '../../logic/models/dictionary.model.dart';
import '../../logic/models/listquestion.model.dart';
import '../smarttexr.dart';
import '../youtube_video_section.dart';

Future<void> showSuccessDialog(
  BuildContext context, {
  String title = 'Thành công',
  String message = 'Thao tác đã hoàn tất!',
  Duration? autoCloseAfter,
  bool barrierDismissible = true,
  IconData icon = Icons.check_circle,
  Color? accentColor,
  VoidCallback? onClosed,
}) async {
  final theme = Theme.of(context);
  final future = showDialog<void>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: Colors.black54,
    builder: (ctx) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SvgPicture.asset(AppIcons.imgPassSetting),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColor.textpriCol),
              ),
              const SizedBox(height: 16),
              const SizedBox(
                width: double.infinity,
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
          ),
        ),
      );
    },
  );

  if (autoCloseAfter != null) {
    Future.delayed(autoCloseAfter, () {
      final navigator = Navigator.of(context, rootNavigator: true);
      if (navigator.canPop()) navigator.pop();
    });
  }

  await future;
  onClosed?.call();
}

Future<void> showRemoveBottomSheet(
  BuildContext context, {
  String title = 'Remove From Bookmark?',
  String message = 'Thao tác đã hoàn tất!',
  String primaryText = 'Yes, Remove',
  VoidCallback? onPrimary,
  String? secondaryText = 'Cancel',
  VoidCallback? onSecondary,
  bool isDismissible = true,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: isDismissible,
    backgroundColor: const Color(0xffF5F9FF),
    barrierColor: Colors.black54,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      final bottom = MediaQuery.of(ctx).viewInsets.bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottom + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44, height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(title, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.all(18.0),
              child: SizedBox(
                width: double.infinity,
                child: Row(
                  children: [
                    Flexible(
                      flex: 1,
                      child: Container(
                        height: 150,
                        decoration: const BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.horizontal(left: Radius.circular(20)),
                        ),
                      ),
                    ),
                    Flexible(
                      flex: 2,
                      child: Container(
                        height: 150,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text('courses', style: TextStyle(color: AppColor.buttomThirdCol, fontWeight: FontWeight.w500)),
                                  const Spacer(),
                                  SvgPicture.asset(AppVector.iconTag),
                                ],
                              ),
                              const SizedBox(height: 5),
                              const Text("topic", style: TextStyle(color: AppColor.textpriCol, fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (secondaryText != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        onSecondary?.call();
                      },
                      child: Text(secondaryText, style: const TextStyle(color: Colors.black)),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      onPrimary?.call();
                    },
                    child: Text(primaryText),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

// --- POPUP THOÁT BÀI THI (Y HỆT HÌNH Screenshot 2026-03-25) ---
Future<void> showBackModalExam(BuildContext context) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: true, // Cho phép bấm ra ngoài để đóng
    builder: (BuildContext dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                "Thoát bài thi",
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 12),
              const Text(
                'Tiến độ làm bài của bạn sẽ không được lưu nếu bạn thoát bây giờ. Bạn có chắc muốn dừng lại không?',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black87, fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Hủy", style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w500)),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    child: const Text("Thoát", style: TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

// --- POPUP NỘP BÀI (Y HỆT HÌNH Screenshot 2026-03-25) ---
Future<void> showSuccessModalExam(
  BuildContext context, {
  VoidCallback? onConfirm,
  int answeredCount = 0,
  int totalQuestions = 1, 
}) async {
  
  bool isCompleted = answeredCount >= totalQuestions && totalQuestions > 0;
  String title = isCompleted ? "Nộp bài sớm" : "Chưa hoàn thành";
  String content = isCompleted 
      ? "Vẫn còn thời gian kiểm tra.\nBạn có muốn nộp bài không?" 
      : "Bạn vẫn chưa hoàn thành toàn bộ câu hỏi. Bạn có muốn nộp bài luôn không?";

  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 12),
              Text(
                content,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black87, fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Làm tiếp", style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w500)),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirm?.call();
                    },
                    child: const Text("Nộp bài", style: TextStyle(color: Color(0xFF3B82F6), fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

// --- BOTTOM SHEET DANH SÁCH REVIEW (Y HỆT HÌNH image_7d1684.jpg) ---
Future<void> showListAnswerBottomSheet(
  BuildContext context, {
  required List<ListQuestion> questions,
  required Map<String, String?> userAnswers,
  required int currentQuestionIndex,
  required Set<int> flaggedQuestions,
  required Function(int index) onJumpToQuestion,
  bool isReview = false,
}) async {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: questions.length,
                  itemBuilder: (context, index) {
                    final question = questions[index];
                    final userChoiceStr = userAnswers[question.id];
                    final userChoiceIdx = userChoiceStr != null ? int.tryParse(userChoiceStr) : null;
                    
                    // Nền dòng: Vàng nhạt (Đúng), Đỏ nhạt (Sai)
                    Color rowBgColor = const Color(0xFFFFFBF0); // Vàng cam cực nhạt
                    if (isReview && userChoiceIdx != null && userChoiceIdx != question.correctIndex) {
                      rowBgColor = const Color(0xFFFFF0F0); // Đỏ nhạt
                    } else if (!isReview) {
                      rowBgColor = Colors.white; // Chế độ làm bài
                    }

                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        onJumpToQuestion(index);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: rowBgColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 60,
                              child: Text(
                                "Câu ${index + 1}",
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
                              ),
                            ),
                            const Spacer(),
                            
                            // 4 Vòng tròn A B C D (Mặc định trắng)
                            Row(
                              children: List.generate(4, (i) {
                                final label = String.fromCharCode(65 + i);
                                bool isCorrect = isReview && (i == question.correctIndex);
                                bool isSelected = userChoiceIdx == i;

                                Color circleBg = Colors.white;
                                Color textColor = Colors.black87;

                                if (isReview) {
                                  if (isCorrect) {
                                    circleBg = const Color(0xFF22C55E); // Đúng -> Xanh lá
                                    textColor = Colors.white;
                                  } else if (isSelected) {
                                    circleBg = const Color(0xFFEF4444); // Sai -> Đỏ
                                    textColor = Colors.white;
                                  }
                                } else {
                                  circleBg = const Color(0xFFE2E8F0);
                                  if (isSelected) {
                                    circleBg = const Color(0xFF1E3365);
                                    textColor = Colors.white;
                                  }
                                }

                                return Container(
                                  margin: const EdgeInsets.only(left: 12),
                                  width: 32, height: 32,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: circleBg,
                                  ),
                                  child: Center(
                                    child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textColor)),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Nút Đóng
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(30)),
                    child: const Center(child: Text("Đóng", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54))),
                  ),
                ),
              )
            ],
          );
        },
      );
    },
  );
}

Future<void> _openYoutubeApp(String url) async {
  final uri = Uri.parse(url);
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

Future<void> showExplanationModal(
  BuildContext context,
  String explanation, {
  String? youtubeUrl,
  List<DictionaryTerm> dictionary = const [],
}) async {
  await showDialog(
    context: context,
    useRootNavigator: true,
    builder: (ctx) {
      return AlertDialog(
        title: const Text("Giải thích đáp án", style: TextStyle(color: AppColor.buttonprimaryCol, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: MediaQuery.of(ctx).size.width * 0.9,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (youtubeUrl != null && youtubeUrl.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: YoutubeVideoSection(key: const ValueKey('youtube-player'), videoUrl: youtubeUrl),
                  ),
                  const SizedBox(height: 16),
                ],
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    onPressed: () => _openYoutubeApp(""),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text("Mở trên YouTube"),
                  ),
                ),
                const SizedBox(height: 16),
                const Text("Nội dung giải thích:", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 8),
                SmartText(
                  text: explanation,
                  dictionary: dictionary,
                  onTermTap: (term) => showTermDetailModal(context, term),
                  style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
                ),
              ],
            ),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Đóng"))],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );
    },
  );
}

void showTermDetailModal(BuildContext context, DictionaryTerm term) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) {
      return Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20), decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            ),
            Text(term.term, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Flexible(child: SingleChildScrollView(physics: const BouncingScrollPhysics(), child: Text(term.definition, style: const TextStyle(fontSize: 16, height: 1.4)))),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: AppColor.buttonprimaryCol, foregroundColor: Colors.white),
                child: const Text("Đóng"),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> openTikTok(String url) async {
  try {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (e) {
    debugPrint('Không mở được TikTok: $e');
  }
}

void showTikTokAd(
  BuildContext context,
  String videoMp4Url,
  String tiktokOpenUrl,
  VoidCallback onClosed,
) {
  showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) {
      return _FullPageAdContent(videoMp4Url: videoMp4Url, tiktokUrl: tiktokOpenUrl, onClosed: onClosed);
    },
  );
}

class _FullPageAdContent extends StatefulWidget {
  final String videoMp4Url;
  final String tiktokUrl;
  final VoidCallback onClosed;

  const _FullPageAdContent({required this.videoMp4Url, required this.tiktokUrl, required this.onClosed});

  @override
  State<_FullPageAdContent> createState() => _FullPageAdContentState();
}

class _FullPageAdContentState extends State<_FullPageAdContent> {
  int _secondsToClose = 5;
  int _totalSecondsLeft = 30;
  Timer? _timer;
  VideoPlayerController? _videoController;
  bool _isStarted = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      final storageRef = FirebaseStorage.instance.ref().child(widget.videoMp4Url);
      final String downloadUrl = await storageRef.getDownloadURL();
      _videoController = VideoPlayerController.networkUrl(Uri.parse(downloadUrl));
      await _videoController!.initialize();
      if (!mounted) return;
      setState(() => _isStarted = true);
      _videoController!..setLooping(true)..play();
      _startTimers();
    } catch (e) {
      debugPrint("Lỗi: $e");
      _closeAd();
    }
  }

  void _startTimers() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_secondsToClose > 0) _secondsToClose--;
        if (_totalSecondsLeft > 0) _totalSecondsLeft--;
        else _closeAd();
      });
    });
  }

  void _closeAd() {
    _timer?.cancel();
    _videoController?.pause();
    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      widget.onClosed();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          GestureDetector(
            onTap: () => openTikTok(widget.tiktokUrl),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 500),
              opacity: _isStarted ? 1.0 : 0.0,
              child: _videoController != null && _videoController!.value.isInitialized
                  ? FittedBox(fit: BoxFit.cover, child: SizedBox(width: _videoController!.value.size.width, height: _videoController!.value.size.height, child: VideoPlayer(_videoController!)))
                  : const SizedBox.shrink(),
            ),
          ),
          if (_isStarted) ...[
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              right: 20,
              child: _secondsToClose > 0 ? _buildTimerBadge("Đóng sau ${_secondsToClose}s") : _buildCloseButton(),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                margin: const EdgeInsets.only(bottom: 30),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white24)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.av_timer, color: Colors.white70, size: 18),
                    const SizedBox(width: 8),
                    Text("Video sẽ tự tắt sau ", style: TextStyle(color: Colors.white70, fontSize: 13.sp)),
                    Text("${_totalSecondsLeft}s", style: TextStyle(color: Colors.orangeAccent, fontSize: 14.sp, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimerBadge(String text) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)), child: Text(text, style: const TextStyle(color: Colors.white)));
  }

  Widget _buildCloseButton() {
    return IconButton(onPressed: _closeAd, icon: const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.close, color: Colors.white)));
  }
}