import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_markdown/flutter_markdown.dart';

List<ChatMessage> _globalChatHistory = [];
String? _globalSessionId;

class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}

class ChatBotSheet extends StatefulWidget {
  final VoidCallback onDismiss;
  const ChatBotSheet({super.key, required this.onDismiss});

  static void show(BuildContext context, {required VoidCallback onDismiss}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Cho phép tùy chỉnh chiều cao
      backgroundColor: Colors.transparent, // Nền trong suốt để thấy margin
      barrierColor: Colors.black.withOpacity(0.4), // Làm mờ nền app phía sau
      builder: (context) => Padding(
        // Đẩy toàn bộ nội dung lên khi bàn phím xuất hiện
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: ChatBotSheet(onDismiss: onDismiss),
      ),
    ).then((_) => onDismiss());
  }

  @override
  State<ChatBotSheet> createState() => _ChatBotSheetState();
}

class _ChatBotSheetState extends State<ChatBotSheet> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;
  bool _isExpanded = false; 

  // ĐÃ FIX 301: Thêm dấu "/" ở cuối cùng (Cực kỳ quan trọng với Backend)
  // Nếu vẫn lỗi, Trúc thử đổi thành: 'https://app-ccmg-service.automationland.vn/ai/chat/' nha
  final String _apiUrl = 'https://app-ccmg-service.automationland.vn/ai/chat/';

  @override
  void initState() {
    super.initState();
    if (_globalChatHistory.isEmpty) {
      _globalChatHistory.add(ChatMessage(
        text: "**Chào bạn! Mình là Trợ lý Ôn thi Chứng chỉ Hành nghề Môi giới Bất động sản,**\n\nchuyên hỗ trợ các bạn ôn thi sát hạch Chứng chỉ Hành nghề Môi giới Bất động sản tại Việt Nam. Mình có thể giúp bạn với những nội dung sau:\n\n* Trả lời, giải thích câu hỏi trắc nghiệm từ bộ đề thi sát hạch.\n* Tra cứu và giải thích các quy định pháp luật liên quan đến bất động sản.\n* Giải thích thuật ngữ chuyên ngành bất động sản một cách dễ hiểu.\n\nNếu bạn có câu hỏi cụ thể nào, hãy cho mình biết nhé!",
        isUser: false,
      ));
    }
  }

  Future<void> _sendMessage() async {
    final query = _textController.text.trim();
    if (query.isEmpty) return;

    _textController.clear();
    setState(() {
      _globalChatHistory.add(ChatMessage(text: query, isUser: true));
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "query": query,
          "user_id": "truc-nguyen",
          "session_id": _globalSessionId,
          "top_k": 5,
          "filters": null
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        setState(() {
          if (data['session_id'] != null) _globalSessionId = data['session_id'];
          _globalChatHistory.add(ChatMessage(text: data['answer'] ?? "Không có câu trả lời từ API.", isUser: false));
        });
      } else {
        setState(() => _globalChatHistory.add(ChatMessage(text: "❌ Lỗi Server: Code ${response.statusCode}\nChi tiết: ${response.body}", isUser: false)));
      }
    } catch (e) {
      setState(() => _globalChatHistory.add(ChatMessage(text: "❌ Lỗi kết nối mạng/Hệ thống:\n$e", isUser: false)));
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      // --- UPDATE: THIẾT LẬP MARGIN ĐỂ KHÔNG ĐỤNG MÉP ---
      margin: EdgeInsets.only(
        left: 16.w, 
        right: 16.w, 
        bottom: 24.h, // Cách đáy
        top: 60.h,    // Cách đỉnh
      ),
      height: _isExpanded ? screenHeight * 0.85 : screenHeight * 0.65, // Chiều cao hợp lý
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r), // Bo tròn CẢ 4 GÓC
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 15, offset: Offset(0, 5))],
      ),
      child: Column(
        children: [
          // --- HEADER GIỐNG HÌNH 3 CỦA BẠN ---
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
            child: Row(
              children: [
                // Dấu X bên trái
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(Icons.close, color: Colors.grey.shade600, size: 20.sp),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.all(6.w),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                SizedBox(width: 12.w),
                // Logo Bot
                Image.asset('assets/logo/BOT_Final.png', width: 36.w, height: 36.w),
                SizedBox(width: 12.w),
                // Text Assistant
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Trợ Lý AI Q-Broker", style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                      Row(
                        children: [
                          Text("Trợ lý trực tuyến", style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600)),
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                            decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(4.r)),
                            child: Text("Beta", style: TextStyle(fontSize: 9.sp, color: Colors.red.shade700, fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Nút Phóng to thu nhỏ ở giữa
          Center(
            child: TextButton.icon(
              onPressed: () => setState(() => _isExpanded = !_isExpanded),
              icon: Icon(_isExpanded ? Icons.fullscreen_exit : Icons.fullscreen, size: 14.sp, color: Colors.grey.shade600),
              label: Text(_isExpanded ? "Thu nhỏ" : "Phóng to", style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600)),
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade200, thickness: 1),
          
          // --- BODY (LỊCH SỬ CHAT) ---
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.all(16.w),
              itemCount: _globalChatHistory.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _globalChatHistory.length) return _buildLoading();
                final msg = _globalChatHistory[index];
                return _buildBubble(msg);
              },
            ),
          ),
          
          // --- KHUNG NHẬP CHAT ---
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildBubble(ChatMessage msg) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: msg.isUser ? const Color(0xFF1E3A8A) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16.r).copyWith(
            bottomRight: msg.isUser ? const Radius.circular(0) : const Radius.circular(16),
            topLeft: !msg.isUser ? const Radius.circular(0) : const Radius.circular(16),
          ),
        ),
        child: MarkdownBody(
          data: msg.text,
          styleSheet: MarkdownStyleSheet(
            p: TextStyle(color: msg.isUser ? Colors.white : Colors.black87, fontSize: 14.sp),
            strong: TextStyle(color: msg.isUser ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildLoading() => const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator(strokeWidth: 2));

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(24.r)),
              child: TextField(
                controller: _textController,
                decoration: const InputDecoration(hintText: "Nhập câu hỏi của bạn...", border: InputBorder.none, isDense: true),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            decoration: BoxDecoration(color: Colors.blueGrey.shade50, shape: BoxShape.circle),
            child: IconButton(icon: Icon(Icons.send, color: Colors.blueGrey.shade600), onPressed: _sendMessage),
          ),
        ],
      ),
    );
  }
}