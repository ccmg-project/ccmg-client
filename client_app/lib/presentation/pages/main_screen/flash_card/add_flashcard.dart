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
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _subtitleController = TextEditingController();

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
    if (!_formKey.currentState!.validate() || _cards.isEmpty) return;

    setState(() => _isLoading = true);

    final newSet = FlashcardSet(
      id: '',
      title: _titleController.text.trim(),
      subtitle: _subtitleController.text.trim(),
      difficulty: _difficulty,
    );

    try {
      final setId = await _flashcardService.addFlashcardSet(newSet);

      for (var card in _cards) {
        await _flashcardService.addCard(setId, card);
      }

      _confettiController.play();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tạo bộ đề thành công!'),
            backgroundColor: Colors.green,
          ),
        );

        await Future.delayed(const Duration(seconds: 2));
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ================= ADD CARD =================
  void _showAddCardDialog() {
    String question = '';
    String answer = '';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          bool isValid = question.isNotEmpty && answer.isNotEmpty;

          return AlertDialog(
            title: const Text('Thêm thẻ'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: 'Câu hỏi'),
                  onChanged: (v) => setDialogState(() => question = v),
                ),
                TextField(
                  decoration: const InputDecoration(labelText: 'Đáp án'),
                  onChanged: (v) => setDialogState(() => answer = v),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Hủy'),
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
                child: const Text('Thêm'),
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
      appBar: AppBar(
        title: const Text('Tạo Flashcard'),
        backgroundColor: Colors.blue,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildTextField(
                    controller: _titleController,
                    label: 'Tiêu đề',
                    validator: (v) =>
                        v!.isEmpty ? 'Không được để trống' : null,
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _subtitleController,
                    label: 'Mô tả',
                  ),
                  const SizedBox(height: 12),

                  _buildDifficulty(),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: _showAddCardDialog,
                    child: const Text('Thêm thẻ'),
                  ),

                  const SizedBox(height: 10),

                  if (_cards.isEmpty)
                    const Text('Chưa có thẻ')
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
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

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),

          // confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: 0.5,
              emissionFrequency: 0.05,
              numberOfParticles: 30,
            ),
          ),
        ],
      ),

      floatingActionButton: _isLoading
          ? const CircularProgressIndicator()
          : FloatingActionButton.extended(
              onPressed: _cards.isEmpty ? null : _createSet,
              label: const Text('Lưu'),
              icon: const Icon(Icons.save),
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildDifficulty() {
    return DropdownButtonFormField<String>(
      value: _difficulty,
      items: const [
        DropdownMenuItem(value: 'Dễ', child: Text('Dễ')),
        DropdownMenuItem(value: 'Trung bình', child: Text('Trung bình')),
        DropdownMenuItem(value: 'Khó', child: Text('Khó')),
      ],
      onChanged: (v) => setState(() => _difficulty = v!),
      decoration: const InputDecoration(labelText: 'Độ khó'),
    );
  }
}