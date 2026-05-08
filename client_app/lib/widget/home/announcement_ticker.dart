import 'dart:async';
import 'package:client_app/logic/home/providers/announcement_provider.dart';
import 'package:client_app/logic/home/domain/entities/announcement.entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:firebase_core/firebase_core.dart';

class AnnouncementTicker extends ConsumerStatefulWidget {
  const AnnouncementTicker({super.key});

  @override
  ConsumerState<AnnouncementTicker> createState() => _AnnouncementTickerState();
}

class _AnnouncementTickerState extends ConsumerState<AnnouncementTicker> {

  Color _getBackgroundColor(String type) {
    switch (type) {
      case 'warning':
        return const Color(0xFFFFF4E5); // Light Orange
      case 'important':
        return const Color(0xFFFFEBEE); // Light Red
      case 'info':
      default:
        return const Color(0xFFE3F2FD); // Light Blue
    }
  }

  Color _getIconColor(String type) {
    switch (type) {
      case 'warning':
        return Colors.orange;
      case 'important':
        return Colors.red;
      case 'info':
      default:
        return Colors.blue;
    }
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'warning':
        return Icons.warning_amber_rounded;
      case 'important':
        return Icons.campaign_rounded;
      case 'info':
      default:
        return Icons.info_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final announcementState = ref.watch(activeAnnouncementsProvider);

    return announcementState.when(
      data: (announcements) {
        if (announcements.isEmpty) return const SizedBox.shrink();

        final currentAnnouncement = announcements.first;

        return GestureDetector(
          // Thêm tính năng ẩn debug: giữ lì vào thanh thông báo sẽ hiện Project ID
          onLongPress: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Firebase Project ID: ${Firebase.app().options.projectId}',
                ),
              ),
            );
          },
          child: Container(
            width: double.infinity,
            height: 48.h, // Fixed height for smoother alignment
            margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: _getBackgroundColor(currentAnnouncement.type),
              borderRadius: BorderRadius.circular(30.r),
              border: Border.all(
                color: _getIconColor(currentAnnouncement.type).withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 12.w, right: 8.w),
                  child: Icon(
                    _getIcon(currentAnnouncement.type),
                    color: _getIconColor(currentAnnouncement.type),
                    size: 20.sp,
                  ),
                ),
                Expanded(
                  child: ClipRect(
                    child: _MarqueeText(
                      text: currentAnnouncement.title,
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (error, stack) => const SizedBox.shrink(),
    );
  }
}

class _MarqueeText extends StatefulWidget {
  final String text;
  final TextStyle style;

  const _MarqueeText({required this.text, required this.style});

  @override
  State<_MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<_MarqueeText>
    with SingleTickerProviderStateMixin {
  late ScrollController _scrollController;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );

    // Start scrolling after layout
    WidgetsBinding.instance.addPostFrameCallback((_) => _startScrolling());
  }

  void _startScrolling() async {
    if (!mounted) return;

    // Simple infinite scroll logic
    // NOTE: For a perfect loop, we usually duplicate text or use 2 ListView items.
    // Here we use a simple "animate to end, jump to start" loop.

    while (mounted) {
      if (_scrollController.hasClients) {
        final maxScroll = _scrollController.position.maxScrollExtent;
        if (maxScroll > 0) {
          // Speed: 30 pixels per second
          final duration = Duration(milliseconds: (maxScroll * 35).round());

          await _scrollController.animateTo(
            maxScroll,
            duration: duration,
            curve: Curves.linear,
          );

          // Wait a bit at the end
          await Future.delayed(const Duration(milliseconds: 500));

          if (mounted) {
            _scrollController.jumpTo(0);
          }
        } else {
          await Future.delayed(const Duration(seconds: 1));
        }
      } else {
        await Future.delayed(const Duration(seconds: 1));
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(), // Disable user scroll
      children: [
        SizedBox(width: 10.w), // Initial padding
        Center(child: Text(widget.text, style: widget.style)),
        SizedBox(width: 50.w), // Padding at end to ensure full scroll
      ],
    );
  }
}
