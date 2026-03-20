import 'package:client_app/controllers/flashcard.controller.dart';
import 'package:client_app/logic/controllers/flashcard.controller.dart';
import 'package:client_app/logic/models/flashcard_card.model.dart';
import 'package:client_app/logic/models/flashcard_set.model.dart';
import 'package:client_app/models/flashcard_card.model.dart';
import 'package:client_app/models/flashcard_set.model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

class FlashcardSetDetailPage extends StatefulWidget {
  final FlashcardSet set;

  const FlashcardSetDetailPage({super.key, required this.set});

  @override
  State<FlashcardSetDetailPage> createState() =>
      _FlashcardSetDetailPageState();
}

class _FlashcardSetDetailPageState extends State<FlashcardSetDetailPage> {
  final FlashcardService _flashcardService = FlashcardService();
  final PageController _pageController = PageController();

  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _updateProgress(String cardId,
      {bool? isCompleted, bool? isMarked}) {
    _flashcardService.updateProgress(
      cardId,
      isCompleted: isCompleted,
      isMarked: isMarked,
    );
  }

  // ================= STREAM =================
  Stream<Map<String, dynamic>> _combinedStream() {
    final cardsStream = _flashcardService.getCards(widget.set.id);
    final userId = _flashcardService.userId;

    if (userId == null) {
      return cardsStream.map((cards) => {
            'cards': cards,
            'progress': <String, dynamic>{},
          });
    }

    final progressStream = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('progress')
        .snapshots();

    return Rx.combineLatest2(
      cardsStream,
      progressStream,
      (List<FlashcardCard> cards, QuerySnapshot progressSnapshot) {
        final progressMap = {
          for (var doc in progressSnapshot.docs)
            doc.id: {
              'isCompleted': doc.data().toString().contains('isCompleted')
                  ? doc['isCompleted'] ?? false
                  : false,
              'isMarked': doc.data().toString().contains('isMarked')
                  ? doc['isMarked'] ?? false
                  : false,
            }
        };

        return {
          'cards': cards,
          'progress': progressMap,
        };
      },
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.set.title),
        backgroundColor: Colors.blue,
      ),
      body: StreamBuilder<Map<String, dynamic>>(
        stream: _combinedStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Lỗi: ${snapshot.error}"));
          }

          if (!snapshot.hasData) {
            return const Center(child: Text("Không có dữ liệu"));
          }

          final cards = snapshot.data!['cards'] as List<FlashcardCard>;
          final progress =
              snapshot.data!['progress'] as Map<String, dynamic>;

          if (cards.isEmpty) {
            return const Center(child: Text('Chưa có thẻ nào'));
          }

          return Column(
            children: [
              const SizedBox(height: 10),
              Text(
                'Thẻ ${_currentIndex + 1} / ${cards.length}',
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 10),

              // ================= CARD VIEW =================
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: cards.length,
                  onPageChanged: (i) => setState(() => _currentIndex = i),
                  itemBuilder: (_, index) {
                    final card = cards[index];
                    final state = progress[card.id] ?? {};

                    return CardWidget(
                      key: ValueKey(card.id),
                      card: card,
                      isMarked: state['isMarked'] ?? false,
                      isCompleted: state['isCompleted'] ?? false,
                      onToggleMarked: (v) =>
                          _updateProgress(card.id, isMarked: v),
                      onToggleCompleted: (v) =>
                          _updateProgress(card.id, isCompleted: v),
                    );
                  },
                ),
              ),

              _buildControlBar(cards.length),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  Widget _buildControlBar(int total) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ElevatedButton(
            onPressed: _currentIndex > 0
                ? () => _pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    )
                : null,
            child: const Text('Trước'),
          ),
          ElevatedButton(
            onPressed: _currentIndex < total - 1
                ? () => _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    )
                : null,
            child: const Text('Sau'),
          ),
        ],
      ),
    );
  }
}

// ================= CARD =================
class CardWidget extends StatelessWidget {
  final FlashcardCard card;
  final bool isMarked;
  final bool isCompleted;
  final ValueChanged<bool> onToggleMarked;
  final ValueChanged<bool> onToggleCompleted;

  const CardWidget({
    super.key,
    required this.card,
    required this.isMarked,
    required this.isCompleted,
    required this.onToggleMarked,
    required this.onToggleCompleted,
  });

  Widget _content(String text, bool isFront) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: isFront ? Colors.white : Colors.blue.shade100,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isFront ? Colors.black : Colors.blue.shade900,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FlipCard(
              key: ValueKey("flip_${card.id}"),
              front: _content(card.question, true),
              back: _content(card.answer, false),
            ),
          ),
        ),

        // ================= ACTION =================
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(
                isMarked ? Icons.bookmark : Icons.bookmark_border,
                color: Colors.orange,
                size: 30,
              ),
              onPressed: () => onToggleMarked(!isMarked),
            ),
            const SizedBox(width: 40),
            IconButton(
              icon: Icon(
                isCompleted ? Icons.check_circle : Icons.circle_outlined,
                color: isCompleted ? Colors.green : Colors.grey,
                size: 30,
              ),
              onPressed: () => onToggleCompleted(!isCompleted),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}


