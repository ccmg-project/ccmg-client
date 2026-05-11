import 'package:client_app/presentation/atoms/assets/app_icons.dart';
import 'package:client_app/presentation/atoms/assets/app_vectors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:client_app/logic/dictionary/domain/entities/dictionary_entity.dart';
import 'package:client_app/logic/dictionary/providers/dictionary_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:client_app/widget/modal/show_modal.dart';

class DictionaryPage extends ConsumerStatefulWidget {
  final VoidCallback? onBackToHome;

  const DictionaryPage({super.key, this.onBackToHome});

  @override
  ConsumerState<DictionaryPage> createState() => _DictionaryPageState();
}

class _DictionaryPageState extends ConsumerState<DictionaryPage> {
  String _search = "";
  List<DictionaryEntity> _terms = [];

  @override
  void initState() {
    super.initState();
    _loadTerms();
  }

  void _loadTerms() async {
    // Keep this logic for now but read from Riverpod
  }

  void _showTermDetail(DictionaryEntity term) {
    showTermDetailModal(context, term);
  }

  @override
  Widget build(BuildContext context) {
    final asyncTerms = ref.watch(dictionaryListProvider);
    _terms = asyncTerms.value ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            IconButton(
              onPressed: () {
                if (widget.onBackToHome != null) {
                  widget.onBackToHome!();
                } else {
                  // Chỉ dùng pop() làm fallback nếu nó được push lên như một Route
                  Navigator.of(context).pop();
                }
              },
              icon: Image.asset(AppIcons.imgBack, color: Colors.black),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      _search = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Tìm thuật ngữ…",
                    prefixIcon: IconButton(
                      onPressed: () {
                        // TODO: Search nếu cần
                      },
                      icon: SvgPicture.asset(
                        AppVector.iconSearch,
                        width: 22,
                        height: 22,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Colors.blueAccent,
                        width: 1.2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: asyncTerms.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: _terms
                        .where(
                          (item) => item.term.toLowerCase().contains(
                            _search.toLowerCase(),
                          ),
                        )
                        .length,
                    itemBuilder: (context, index) {
                      final filtered = _terms
                          .where(
                            (item) => item.term.toLowerCase().contains(
                              _search.toLowerCase(),
                            ),
                          )
                          .toList();

                      final term = filtered[index];
                      return _buildTermCard(term);
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildTermCard(DictionaryEntity term) {
    return InkWell(
      onTap: () => _showTermDetail(term),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blueAccent, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    term.term,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    term.definition,
                    style: TextStyle(color: Colors.grey.shade600, height: 1.4),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
