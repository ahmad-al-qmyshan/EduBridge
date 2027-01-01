import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AIMentorScreen extends StatefulWidget {
  const AIMentorScreen({super.key});

  @override
  State<AIMentorScreen> createState() => _AIMentorScreenState();
}

class _AIMentorScreenState extends State<AIMentorScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, String>> _messages = []; // تخزين سجل المحادثة
  bool _isLoading = false;

  // ضع هنا المفتاح الخاص بك
  final String _apiKey = const String.fromEnvironment('GEMINI_API_KEY');

  late final GenerativeModel _model;
  late final ChatSession _chat;

  @override
  void initState() {
    super.initState();
    // إعداد النموذج وبدء جلسة محادثة
    _model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);
    _chat = _model.startChat();
    if (_apiKey.isEmpty) {
      _messages.add({"role": "ai", "text": "المساعد الذكي غير مفعّل حاليًا لأن مفتاح الخدمة غير مضبوط في بيئة التشغيل."});
    }

    // رسالة ترحيبية أولية
    _messages.add({
      "role": "ai",
      "text": "أهلاً بك يا بطل! أنا مساعدك الذكي في EduBridge. كيف يمكنني مساعدتك في مسيرتك المهنية اليوم؟ يمكنك سؤالي عن أي شيء أو تزويدي برابط سيرتك الذاتية لتحليلها."
    });
  }

  Future<void> _sendMessage() async {
    final userMessage = _messageController.text.trim();
    if (userMessage.isEmpty || _apiKey.isEmpty) return;

    setState(() {
      _messages.add({"role": "user", "text": userMessage});
      _isLoading = true;
    });
    _messageController.clear();

    try {
      final response = await _chat.sendMessage(Content.text(userMessage));
      setState(() {
        _messages.add({"role": "ai", "text": response.text ?? "عذراً، لم أفهم ذلك."});
      });
    } catch (e) {
      setState(() {
        _messages.add({"role": "ai", "text": "حدث خطأ في الاتصال، تأكد من مفتاح API والإنترنت."});
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("المساعد الذكي EduBridge"),
        backgroundColor: primaryColor,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // منطقة عرض الرسائل
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                bool isUser = msg["role"] == "user";
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? primaryColor : Colors.grey[300],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      msg["text"]!,
                      style: TextStyle(color: isUser ? Colors.white : Colors.black, fontSize: 16),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading) const LinearProgressIndicator(color: primaryColor),
          // منطقة إدخال الرسائل والرابط
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: "اسألني أي شيء أو ضع رابط الـ CV...",
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: primaryColor),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}