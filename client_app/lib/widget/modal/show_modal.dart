import 'dart:async';
import 'package:client_app/presentation/atoms/assets/app_icons.dart'; 
import 'package:client_app/presentation/atoms/assets/app_vectors.dart';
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
      if (context.mounted) { 
         Navigator.of(context, rootNavigator: true).pop();
      }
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

// --- POPUP THOÁT BÀI THI ---
Future<void> showBackModalExam(BuildContext context) async {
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

// --- POPUP NỘP BÀI ---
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

Widget _buildAnswerButton({
  required String label,
  required int index,
  required String? userSelectedIndex,
  required int correctIndex,
  required bool isReview,
}) {
  // --- MÀU SẮC THEO BẢNG MÀU BRAND ---
  Color bgColor = AppColor.answerUnselectedCircle; // C8D9E6
  Color textColor = AppColor.gray800; // 1E293B

  if (isReview) {
    // --- CHẾ ĐỘ XEM LẠI ---
    if (index == correctIndex) {
      bgColor = AppColor.statusSuccessFill; // Đúng -> Xanh lá
      textColor = AppColor.textWhite;
    } else if (userSelectedIndex == index.toString()) {
      bgColor = AppColor.statusErrorFill; // Chọn sai -> Đỏ
      textColor = AppColor.textWhite;
    }
  } else {
    // --- CHẾ ĐỘ ĐANG LÀM BÀI ---
    if (userSelectedIndex == index.toString()) {
      bgColor = AppColor.brandPrimary; // Đã chọn -> Navy đậm
      textColor = AppColor.textWhite;
    }
  }

  return Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: bgColor,
    ),
    child: Center(
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
    ),
  );
}

Future<void> showListAnswerBottomSheet(
    BuildContext context, {
      required List<ListQuestion> questions,
      required Map<String, String?> userAnswers,
      required int currentQuestionIndex,
      required Set<String> bookmarkedQuestions,
      required Function(int index) onJumpToQuestion,
      required Function(String qId) onToggleBookmark,
      bool isReview = false,
      bool hideBookmark = false,
    }) async {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColor.backgroundPrimary,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return DraggableScrollableSheet(
            initialChildSize: 0.75,
            maxChildSize: 0.95,
            minChildSize: 0.5,
            expand: false,
            builder: (context, scrollController) {
              return Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(color: AppColor.gray300, borderRadius: BorderRadius.circular(10)),
                  ),
                  const SizedBox(height: 24),

                  // Tiêu đề động tùy theo chế độ
                  Text(
                    isReview ? "Kết quả chi tiết" : "Danh sách câu hỏi",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColor.gray800),
                  ),
                  const SizedBox(height: 16),

                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: questions.length,
                      itemBuilder: (context, index) {
                        final question = questions[index];
                        final qId = question.id;
                        final selectedIdx = userAnswers[qId];
                        final isBookmarked = bookmarkedQuestions.contains(qId);
                        final isCurrent = index == currentQuestionIndex;

                        // Logic màu nền
                        Color rowBgColor = AppColor.backgroundPrimary;
                        Color borderColor = isCurrent ? AppColor.brandPrimary : AppColor.gray200;

                        if (isReview) {
                          if (selectedIdx == null) {
                            rowBgColor = AppColor.gray50;
                          } else if (int.tryParse(selectedIdx) != question.correctIndex) {
                            rowBgColor = AppColor.statusErrorBackground;
                            if (isCurrent) borderColor = AppColor.statusErrorFill; // Viền đỏ nếu đang xem câu sai
                          } else {
                            rowBgColor = AppColor.statusSuccessBackground;
                            if (isCurrent) borderColor = AppColor.statusSuccessFill; // Viền xanh nếu đang xem câu đúng
                          }
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: rowBgColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: borderColor, width: isCurrent ? 1.8 : 1),
                          ),
                          child: Row(
                            children: [
                              hideBookmark
                                ? const SizedBox(width: 48) // 👈 giữ khoảng trống như IconButton
                                : IconButton(
                                    icon: Icon(
                                      isBookmarked
                                          ? Icons.bookmark
                                          : Icons.bookmark_border_rounded,
                                      color: isBookmarked
                                          ? AppColor.brandStar
                                          : AppColor.gray400,
                                    ),
                                    onPressed: () {
                                      setModalState(() => onToggleBookmark(qId));
                                    },
                                  ),

                              // 2. Phần nội dung chính (Click vào để nhảy câu)
                              Expanded(
                                child: InkWell(
                                  borderRadius: const BorderRadius.horizontal(right: Radius.circular(16)),
                                  onTap: () {
                                    Navigator.pop(context);
                                    onJumpToQuestion(index);
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                                    child: Row(
                                      // Dùng spaceBetween ở đây để "Câu X" ở một bên và "A B C D" ở một bên
                                      // NHƯNG cả hai cụm này đều sẽ thẳng hàng dọc
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Cố định độ rộng chữ "Câu X"
                                        SizedBox(
                                          width: 70, // Đủ rộng cho "Câu 100"
                                          child: Text(
                                            "Câu ${index + 1}",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 18,
                                              color: isCurrent ? (isReview ? AppColor.gray800 : AppColor.brandPrimary) : AppColor.gray800,
                                            ),
                                          ),
                                        ),

                                        // Cụm hiển thị trạng thái A B C D
                                        // Không dùng Expanded ở đây nữa để nó không tự co giãn bậy bạ
                                        Expanded(
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                            children: List.generate(4, (i) {
                                              return _buildAnswerButton(
                                                label: String.fromCharCode(65 + i),
                                                index: i,
                                                userSelectedIndex: selectedIdx,
                                                correctIndex: question.correctIndex,
                                                isReview: isReview,
                                              );
                                            }),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // Nút đóng
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: AppColor.gray100,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Center(
                          child: Text(
                            isReview ? "ĐÓNG" : "QUAY LẠI LÀM BÀI",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColor.gray800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              );
            },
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
        if (_secondsToClose > 0) {
           _secondsToClose--;
        }
        if (_totalSecondsLeft > 0) {
           _totalSecondsLeft--;
        } else {
           _closeAd();
        }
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
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white24)),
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