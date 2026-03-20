import 'package:client_app/controllers/flashcard.controller.dart';
import 'package:client_app/logic/controllers/flashcard.controller.dart';
import 'package:client_app/logic/models/flashcard_card.model.dart';
import 'package:client_app/logic/models/flashcard_set.model.dart';
import 'package:client_app/models/flashcard_card.model.dart';
import 'package:client_app/models/flashcard_set.model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';

class AddFlashcardSetPage extends StatefulWidget {
  const AddFlashcardSetPage({super.key});

  @override
  State<AddFlashcardSetPage> createState() => _AddFlashcardSetPageState();
}

class _AddFlashcardSetPageState extends State<AddFlashcardSetPage>
    with TickerProviderStateMixin {
  final FlashcardService _flashcardService = FlashcardService();

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();

  String _difficulty = 'Dễ';
  bool _isLoading = false;

  final List<FlashcardCard> _cards = [];

  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  // ================= CREATE SET =================
  Future<void> _createSet() async {
    if (!_formKey.currentState!.validate()) return;
    if (_cards.isEmpty) return;

    setState(() => _isLoading = true);

    final newSet = FlashcardSet(
      id: '',
      title: _titleController.text.trim(),
      subtitle: _subtitleController.text.trim(),
      difficulty: _difficulty,
    );

    try {
      final setId = await _flashcardService.addFlashcardSet(newSet);

      // ✅ FIX: chạy song song (nhanh hơn)
      await Future.wait(
        _cards.map((card) => _flashcardService.addCard(setId, card)),
      );

      _confettiController.play();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tạo bộ đề thành công!'),
          backgroundColor: Colors.green,
        ),
      );

      await Future.delayed(const Duration(seconds: 2));

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Lỗi: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ================= ADD CARD =================
  void _showAddCardDialog() {
    String question = '';
    String answer = '';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) {
          final isValid = question.isNotEmpty && answer.isNotEmpty;

          return AlertDialog(
            title: const Text("Thêm thẻ"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  onChanged: (v) => setDialogState(() => question = v),
                  decoration: const InputDecoration(labelText: "Câu hỏi"),
                ),
                TextField(
                  onChanged: (v) => setDialogState(() => answer = v),
                  decoration: const InputDecoration(labelText: "Đáp án"),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Hủy"),
              ),
              ElevatedButton(
                onPressed: isValid
                    ? () {
                        setState(() {
                          _cards.add(
                            FlashcardCard(
                              id: UniqueKey().toString(),
                              question: question,
                              answer: answer,
                            ),
                          );
                        });
                        Navigator.pop(context);
                      }
                    : null,
                child: const Text("Thêm"),
              ),
            ],
          );
        },
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tạo Flashcard")),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: "Tiêu đề"),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? "Nhập tiêu đề" : null,
                  ),
                  TextFormField(
                    controller: _subtitleController,
                    decoration: const InputDecoration(labelText: "Mô tả"),
                  ),
                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: _showAddCardDialog,
                    child: const Text("Thêm thẻ"),
                  ),

                  Expanded(
                    child: ListView.builder(
                      itemCount: _cards.length,
                      itemBuilder: (_, i) => ListTile(
                        title: Text(_cards[i].question),
                        subtitle: Text(_cards[i].answer),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () =>
                              setState(() => _cards.removeAt(i)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: 0.5,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isLoading ? null : _createSet,
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Icon(Icons.save),
      ),
    );
  }
}