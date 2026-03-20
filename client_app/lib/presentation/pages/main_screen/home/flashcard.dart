import 'package:client_app/config/assets/app_icons.dart';
import 'package:client_app/controllers/flashcard.controller.dart';
import 'package:client_app/core/tokens/app_color.dart';
import 'package:client_app/logic/controllers/flashcard.controller.dart';
import 'package:client_app/logic/models/flashcard_set.model.dart';
import 'package:client_app/models/flashcard_set.model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../flash_card/add_flashcard.dart';
import '../flash_card/flashcard_detail.dart';

class FlashcardPage extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const FlashcardPage({super.key, this.onBackToHome});

  @override
  State<FlashcardPage> createState() => _FlashcardPageState();
}

class _FlashcardPageState extends State<FlashcardPage> {
  final FlashcardService _flashcardService = FlashcardService();

  String _selectedTab = 'Tất cả';

  final Map<String, int> _tabCounts = {
    'Tất cả': 0,
    'Của tôi': 0,
  };

  @override
  void initState() {
    super.initState();
    _loadTabCounts();
  }

  Future<void> _loadTabCounts() async {
    try {
      final all = await _flashcardService.getAllFlashcardSetsFuture();
      if (!mounted) return;

      setState(() {
        _tabCounts['Tất cả'] = all.length;
      });

      final userId = _flashcardService.userId;
      if (userId != null) {
        final mySets =
            await _flashcardService.getSetsCreatedByFuture(userId);

        if (!mounted) return;

        setState(() {
          _tabCounts['Của tôi'] = mySets.length;
        });
      }
    } catch (e) {
      debugPrint("Load tab lỗi: $e");
    }
  }

  void _navigateToAddSet() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddFlashcardSetPage()),
    ).then((_) => _loadTabCounts());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.only(top: 10, left: 16, right: 16),
        child: Column(
          children: [
            _buildTabMenu(),
            const SizedBox(height: 20),
            Expanded(child: _buildFlashcardList()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddSet,
        backgroundColor: AppColor.primaryBlue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // ================= APPBAR =================
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          IconButton(
            onPressed: () {
              if (widget.onBackToHome != null) {
                widget.onBackToHome!();
              } else {
                Navigator.pop(context);
              }
            },
            icon: Image.asset(AppIcons.imgBack, color: Colors.black),
          ),
          const Spacer(),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Flashcard',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Ôn thi chứng chỉ hành nghề BĐS',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= TAB =================
  Widget _buildTabMenu() {
    return Row(
      children: [
        _buildTabButton('Tất cả', _tabCounts['Tất cả']),
        _buildTabButton('Của tôi', _tabCounts['Của tôi']),
      ],
    );
  }

  Widget _buildTabButton(String title, int? count) {
    final isSelected = _selectedTab == title;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: OutlinedButton(
        onPressed: () => setState(() => _selectedTab = title),
        style: OutlinedButton.styleFrom(
          foregroundColor: isSelected ? Colors.white : Colors.blue,
          backgroundColor: isSelected ? Colors.blue : Colors.white,
        ),
        child: Text("$title ${count ?? ''}"),
      ),
    );
  }

  // ================= LIST =================
  Widget _buildFlashcardList() {
    Stream<List<FlashcardSet>> stream;
    final userId = _flashcardService.userId;

    if (_selectedTab == 'Tất cả') {
      stream = _flashcardService.getAllFlashcardSetsStream();
    } else if (_selectedTab == 'Của tôi' && userId != null) {
      stream = _flashcardService.getSetsCreatedBy(userId);
    } else {
      stream = const Stream.empty();
    }

    return StreamBuilder<List<FlashcardSet>>(
      stream: stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final sets = snapshot.data!;

        if (sets.isEmpty) {
          return const Center(child: Text("Không có flashcard"));
        }

        return ListView.builder(
          itemCount: sets.length,
          itemBuilder: (_, i) => FlashcardSetCard(set: sets[i]),
        );
      },
    );
  }
}

// ================= CARD =================
class FlashcardSetCard extends StatelessWidget {
  final FlashcardSet set;

  const FlashcardSetCard({super.key, required this.set});

  @override
  Widget build(BuildContext context) {
    final service = FlashcardService();
    final userId = service.userId;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FlashcardSetDetailPage(set: set),
          ),
        );
      },
      child: StreamBuilder<Map<String, int>>(
        stream: service.getProgressStreamOfSet(set.id),
        builder: (context, snapshot) {
          final total = snapshot.data?['total'] ?? 0;
          final completed = snapshot.data?['completed'] ?? 0;

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: ListTile(
              title: Text(set.title),
              subtitle: Text("$completed/$total"),
              trailing: userId == null
                  ? null
                  : StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .doc(userId)
                          .collection('saved_sets')
                          .doc(set.id)
                          .snapshots(),
                      builder: (context, snapshot) {
                        final isSaved =
                            snapshot.data?.exists == true;

                        return IconButton(
                          icon: Icon(
                            isSaved
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.red,
                          ),
                          onPressed: () =>
                              service.toggleSaveSet(set.id),
                        );
                      },
                    ),
            ),
          );
        },
      ),
    );
  }
}