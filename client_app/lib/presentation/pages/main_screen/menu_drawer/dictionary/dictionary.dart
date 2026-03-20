import 'package:client_app/config/assets/app_icons.dart';
import 'package:client_app/config/assets/app_vectors.dart';
import 'package:client_app/controllers/dictionary.controller.dart';
import 'package:client_app/logic/controllers/dictionary.controller.dart';
import 'package:client_app/logic/models/dictionary.model.dart';
import 'package:client_app/models/dictionary.model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:client_app/widget/modal/show_modal.dart';

class DictionaryPage extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const DictionaryPage({super.key, this.onBackToHome});

  @override
  State<DictionaryPage> createState() => _DictionaryPageState();
}

class _DictionaryPageState extends State<DictionaryPage> {
  final DictionaryController _controller = DictionaryController();

  List<DictionaryTerm> _terms = [];
  List<DictionaryTerm> _filtered = [];

  String _search = "";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTerms();
  }

  Future<void> _loadTerms() async {
    try {
      final data = await _controller.getAllTerms();

      if (!mounted) return;

      setState(() {
        _terms = data;
        _filtered = data;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Lỗi load dictionary: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onSearch(String value) {
    setState(() {
      _search = value;

      _filtered = _terms.where((item) {
        return item.term.toLowerCase().contains(value.toLowerCase());
      }).toList();
    });
  }

  void _showTermDetail(DictionaryTerm term) {
    showTermDetailModal(context, term);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filtered.isEmpty
              ? const Center(child: Text("Không tìm thấy thuật ngữ"))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filtered.length,
                  itemBuilder: (_, index) =>
                      _buildTermCard(_filtered[index]),
                ),
    );
  }

  // ================= APPBAR =================
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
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
          Expanded(
            child: TextField(
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: "Tìm thuật ngữ…",
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(10),
                  child: SvgPicture.asset(
                    AppVector.iconSearch,
                    width: 20,
                  ),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= CARD =================
  Widget _buildTermCard(DictionaryTerm term) {
    return InkWell(
      onTap: () => _showTermDetail(term),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blueAccent),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 4,
            ),
          ],
        ),
        child: Row(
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
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    term.definition,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}