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
  // Gọi dialog chuẩn Material, tự căn giữa.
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
          child: Expanded(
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
                  style: TextStyle(color: AppColor.textpriCol),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  if (autoCloseAfter != null) {
    Future.delayed(autoCloseAfter, () {
      // Tránh lỗi nếu đã đóng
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
  final theme = Theme.of(context);

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: isDismissible,
    backgroundColor: Color(0xffF5F9FF),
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
            // drag handle
            Container(
              width: 44,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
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
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.horizontal(
                            left: Radius.circular(20),
                          ),
                        ),
                      ),
                    ),
                    Flexible(
                      flex: 2,
                      child: Container(
                        height: 150,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.horizontal(
                            right: Radius.circular(20),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'courses',
                                    style: TextStyle(
                                      color: AppColor.buttomThirdCol,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Spacer(),
                                  SvgPicture.asset(AppVector.iconTag),
                                ],
                              ),
                              SizedBox(height: 5),
                              Text(
                                "topic",
                                style: TextStyle(
                                  color: AppColor.textpriCol,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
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

            // Buttons
            Row(
              children: [
                if (secondaryText != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        onSecondary?.call();
                      },
                      child: Text(
                        secondaryText,
                        style: TextStyle(color: Colors.black),
                      ),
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

Future<void> showBackModalExam(BuildContext context) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
        backgroundColor: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Thoát kiểm tra ?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColor.buttonprimaryCol,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
              SizedBox(height: 15),
              Text(
                'Tiến độ làm bài của bạn sẽ không được lưu nếu bạn thoát bây giờ. Bạn có chắc chắn muốn dừng lại không ?',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black38, fontSize: 15),
              ),
              SizedBox(height: 15),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Tiếp tục làm bài"),
              ),
              SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                style: TextButton.styleFrom(
                  backgroundColor: AppColor.priexit, // Màu nền
                  foregroundColor: Colors.white, // Màu chữ
                  // fixedSize: const Size(100, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20), // Bo góc
                  ),
                ),
                child: const Text(
                  'Rời đi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  print("Dialog đã đóng xong.");
}

// Helper build nút đáp án
Widget _buildAnswerButton({
  required String label,
  required int index,
  required int? userSelectedIndex,
  required int correctIndex,
  required bool isReview,
}) {
  Color? bgColor;
  Color textColor = Colors.grey;
  Border? border = Border.all(color: Colors.grey.shade300);

  if (isReview) {
    // LOGIC TRONG TRANG XEM LẠI
    if (index == correctIndex) {
      // Đáp án đúng luôn màu xanh lá
      bgColor = AppColor.reviewCorrectText;
      textColor = AppColor.reviewText;
      border = null;
    } else if (index == userSelectedIndex &&
        userSelectedIndex != correctIndex) {
      // Nếu người dùng chọn index này nhưng nó không phải đáp án đúng -> Màu đỏ
      bgColor = AppColor.reviewIncorrectText;
      textColor = AppColor.reviewText;
      border = null;
    }
  } else {
    // LOGIC TRONG TRANG ĐANG THI
    if (index == userSelectedIndex) {
      bgColor = AppColor.buttonprimaryCol;
      textColor = AppColor.reviewText;
      border = null;
    }
  }

  return Container(
    width: 30.w,
    height: 30.w,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: bgColor,
      shape: BoxShape.circle,
      border: border,
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.bold,
        color: textColor,
      ),
    ),
  );
}

Future<void> showListAnswerBottomSheet(
  BuildContext context, {
  required List<ListQuestion> questions, // Danh sách model câu hỏi
  required Map<String, String?> userAnswers, // Câu trả lời của user
  required int currentQuestionIndex,
  required Set<int> flaggedQuestions,
  required Function(int index) onJumpToQuestion,
  bool isReview = false, // Biến flag để phân biệt chế độ
}) async {
  final double itemHeight = 65.h;
  final ScrollController scrollController = ScrollController(
    initialScrollOffset: currentQuestionIndex > 3
        ? (currentQuestionIndex - 2) * itemHeight
        : 0,
  );

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColor.reviewBg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: Column(
              children: [
                // Thanh kéo modal
                Container(
                  margin: EdgeInsets.only(top: 12.h),
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.h),
                  child: Text(
                    isReview
                        ? "Kết quả chi tiết"
                        : "Danh sách câu hỏi (${userAnswers.length}/${questions.length})",
                    style: TextStyle(
                      color: AppColor.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 18.sp,
                    ),
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    itemCount: questions.length,
                    itemExtent: itemHeight,
                    itemBuilder: (context, index) {
                      final question = questions[index];
                      final String? userChoiceStr = userAnswers[question.id];
                      final int? userChoiceIdx = userChoiceStr != null
                          ? int.tryParse(userChoiceStr)
                          : null;
                      final bool isCurrent = index == currentQuestionIndex;
                      final bool isFlagged = flaggedQuestions.contains(index);

                      // Tính toán màu nền của dòng câu hỏi trong chế độ Review
                      Color rowBgColor = AppColor.reviewBg;
                      if (isReview) {
                        if (userChoiceIdx == null) {
                          rowBgColor = AppColor.reviewNotAnsweredBg; // Chưa làm
                        } else if (userChoiceIdx != question.correctIndex) {
                          rowBgColor = AppColor.reviewCorrectBg; // Sai
                        } else {
                          rowBgColor = AppColor.reviewIncorrectBg; // Đúng
                        }
                      } else if (isCurrent) {
                        rowBgColor = AppColor.buttonprimaryCol.withOpacity(0.1);
                      }

                      return Container(
                        margin: EdgeInsets.symmetric(
                          horizontal: 15.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: rowBgColor,
                          borderRadius: BorderRadius.circular(15.r),
                          border: isCurrent
                              ? Border.all(
                                  color: AppColor.buttonprimaryCol,
                                  width: 1.5,
                                )
                              : null,
                        ),
                        child: Row(
                          children: [
                            Padding(
                              padding: EdgeInsets.only(left: 15.w),
                              child: SizedBox(
                                width: 65.w,
                                child: Text(
                                  "Câu ${index + 1}",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isCurrent
                                        ? AppColor.buttonprimaryCol
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  Navigator.pop(context);
                                  onJumpToQuestion(index);
                                },
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: List.generate(4, (i) {
                                    return _buildAnswerButton(
                                      label: String.fromCharCode(65 + i),
                                      index: i,
                                      userSelectedIndex: userChoiceIdx,
                                      correctIndex: question.correctIndex,
                                      isReview: isReview,
                                    );
                                  }),
                                ),
                              ),
                            ),
                            // Nút Flag (chỉ hiện khi đang làm bài)
                            if (!isReview)
                              IconButton(
                                onPressed: () {
                                  setModalState(() {
                                    if (isFlagged)
                                      flaggedQuestions.remove(index);
                                    else
                                      flaggedQuestions.add(index);
                                  });
                                  onJumpToQuestion(currentQuestionIndex);
                                },
                                icon: Icon(
                                  isFlagged
                                      ? Icons.flag_rounded
                                      : Icons.outlined_flag_rounded,
                                  color: isFlagged
                                      ? Colors.orange
                                      : Colors.grey.shade400,
                                  size: 20.sp,
                                ),
                              )
                            else
                              SizedBox(
                                width: 45.w,
                              ), // Padding giữ layout khi không có nút flag
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

Future<void> showSuccessModalExam(
  BuildContext context, {
  VoidCallback? onConfirm,
}) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                // Dùng const
                "Nộp bài kiểm tra",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColor.buttonprimaryCol,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'BẠN CÓ CHẮC CHẮN MUỐN \n NỘP BÀI KIỂM TRA KHÔNG?',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black38),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  onConfirm?.call();
                },
                child: const Text("Nộp bài kiểm tra"),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => {Navigator.pop(context)},
                child: const Text(
                  "Quay lại",
                  style: TextStyle(
                    color: AppColor.buttonprimaryCol,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  print("Dialog đã đóng xong.");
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
        title: const Text(
          "Giải thích đáp án",
          style: TextStyle(
            color: AppColor.buttonprimaryCol,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SizedBox(
          width: MediaQuery.of(ctx).size.width * 0.9,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(), // Cuộn mượt kiểu iOS
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (youtubeUrl != null && youtubeUrl.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: YoutubeVideoSection(
                      key: const ValueKey('youtube-player'),
                      videoUrl: youtubeUrl,
                    ),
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
                const Text(
                  "Nội dung giải thích:",
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 8),
                SmartText(
                  text: explanation,
                  dictionary: dictionary,
                  onTermTap: (term) => showTermDetailModal(
                    context,
                    term,
                  ), // Tận dụng popup chi tiết
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Đóng"),
          ),
        ],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );
    },
  );
}

// Popup xem chi tiết 1 thuật ngữ
void showTermDetailModal(BuildContext context, DictionaryTerm term) {
  showModalBottomSheet(
    context: context,
    // Bắt buộc có dòng này để BottomSheet có thể cao hơn nửa màn hình nếu cần
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) {
      // Dùng ConstrainedBox để khống chế chiều cao tối đa là 80% màn hình
      return Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Vẫn co giãn theo nội dung
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thanh gạch ngang nhỏ phía trên cho đẹp (Optional)
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            Text(
              term.term,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            // PHẦN CUỘN NẰM Ở ĐÂY
            Flexible(
              // Dùng Flexible để bọc SingleChildScrollView trong Column
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Text(
                  term.definition,
                  style: const TextStyle(fontSize: 16, height: 1.4),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.buttonprimaryCol,
                  foregroundColor: Colors.white,
                ),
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

// --- Quảng cáo Full Màn Hình (Interstitials Style) ---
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
      return _FullPageAdContent(
        videoMp4Url: videoMp4Url,
        tiktokUrl: tiktokOpenUrl,
        onClosed: onClosed,
      );
    },
  );
}

// Widget quản lý logic đếm ngược và UI Full Screen
class _FullPageAdContent extends StatefulWidget {
  final String videoMp4Url;
  final String tiktokUrl;
  final VoidCallback onClosed;

  const _FullPageAdContent({
    required this.videoMp4Url,
    required this.tiktokUrl,
    required this.onClosed,
  });

  @override
  State<_FullPageAdContent> createState() => _FullPageAdContentState();
}

class _FullPageAdContentState extends State<_FullPageAdContent> {
  int _secondsToClose = 5; // 5s để hiện nút đóng
  int _totalSecondsLeft = 30; // 30s để tự đóng video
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
      final storageRef = FirebaseStorage.instance.ref().child(
        widget.videoMp4Url,
      );
      final String downloadUrl = await storageRef.getDownloadURL();

      _videoController = VideoPlayerController.networkUrl(
        Uri.parse(downloadUrl),
      );
      await _videoController!.initialize();

      if (!mounted) return;

      setState(() => _isStarted = true);
      _videoController!
        ..setLooping(true)
        ..play();

      // Bắt đầu đếm ngược đồng thời cả 2 mốc thời gian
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
        // Đếm ngược 5s hiện nút đóng
        if (_secondsToClose > 0) _secondsToClose--;

        // Đếm ngược 30s tự tắt
        if (_totalSecondsLeft > 0) {
          _totalSecondsLeft--;
        } else {
          _closeAd(); // Hết 30s thì tự đóng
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
          // Video Player (Giữ nguyên phần FittedBox của bạn)
          GestureDetector(
            onTap: () => openTikTok(widget.tiktokUrl),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 500),
              opacity: _isStarted
                  ? 1.0
                  : 0.0, // Mờ dần khi chưa xong, hiện lên khi đã play
              child:
                  _videoController != null &&
                      _videoController!.value.isInitialized
                  ? FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: _videoController!.value.size.width,
                        height: _videoController!.value.size.height,
                        child: VideoPlayer(_videoController!),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),

          if (_isStarted) ...[
            // 1. Nút đóng phía trên (Hiện sau 5s)
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              right: 20,
              child: _secondsToClose > 0
                  ? _buildTimerBadge("Đóng sau ${_secondsToClose}s")
                  : _buildCloseButton(),
            ),

            // 2. Card đếm ngược 30s phía dưới
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                margin: const EdgeInsets.only(bottom: 30),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.av_timer, color: Colors.white70, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      "Video sẽ tự tắt sau ",
                      style: TextStyle(color: Colors.white70, fontSize: 13.sp),
                    ),
                    Text(
                      "${_totalSecondsLeft}s",
                      style: TextStyle(
                        color: Colors.orangeAccent,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white)),
    );
  }

  Widget _buildCloseButton() {
    return IconButton(
      onPressed: _closeAd,
      icon: const CircleAvatar(
        backgroundColor: Colors.white24,
        child: Icon(Icons.close, color: Colors.white),
      ),
    );
  }
}
