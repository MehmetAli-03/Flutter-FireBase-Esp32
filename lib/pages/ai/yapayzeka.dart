import 'package:flutter/material.dart';
import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:flutter_gemini/flutter_gemini.dart';

class GeminiChatPage extends StatefulWidget {
  const GeminiChatPage({Key? key}) : super(key: key);

  @override
  State<GeminiChatPage> createState() => _GeminiChatPageState();
}

class _GeminiChatPageState extends State<GeminiChatPage> {
  // Renk Paleti
  final Color primaryGreen = const Color(0xFF1B3D17);
  final Color accentGreen = const Color(0xFF5DB075);
  final Color bgGrey = const Color(0xFFF2F5F2);

  final List<ChatMessage> _messages = [];
  final ChatUser _user = ChatUser(id: '1', firstName: 'Siz');
  final ChatUser _gemini = ChatUser(
      id: '2',
      firstName: 'Rain',
      profileImage: "https://cdn-icons-png.flaticon.com/512/4712/4712035.png"
  );

  final TextEditingController _inputController = TextEditingController();

  final List<String> _quickReplies = [
    "🌤️ Hava Durumu",
    "🌾 Ne ekmeliyim?",
    "📊 Analiz Sayfası",
    "🧪 pH nedir?",
  ];

  @override
  void initState() {
    super.initState();
    // API anahtarın v3 ile bu şekilde ilklendirilir
    Gemini.init(apiKey: 'AIzaSyBc3pkQY0_CbAC3LIXKLVzA4t3RcQFLUcE');

    _messages.add(ChatMessage(
      text: "Selam! Ben Rain. Bugün tarlanı daha verimli hale getirmek için neler yapabiliriz?",
      user: _gemini,
      createdAt: DateTime.now(),
    ));
  }

  // Gemini v3 Uyumlu Mesaj Gönderme
  Future<void> _sendMessage(ChatMessage message) async {
    setState(() => _messages.insert(0, message));

    try {
      // v3'te yanıt alma yapısı
      final response = await Gemini.instance.text(message.text);

      // Hata aldığın yer burasıydı, v3'te en temiz çekme yolu:
      String? replyText = response?.content?.parts?.fold(
          "", (previous, current) => "$previous${current.text ?? ""}");

      if (replyText != null && replyText.trim().isNotEmpty) {
        final reply = ChatMessage(
          text: replyText.trim(),
          user: _gemini,
          createdAt: DateTime.now(),
        );
        setState(() => _messages.insert(0, reply));
      } else {
        _showError("Cevap oluşturulamadı (Boş yanıt).");
      }
    } catch (e) {
      debugPrint("Hata Detayı: $e");
      _showError("Şu an bağlantı kurulamıyor.");
    }
  }

  void _showError(String msg) {
    setState(() => _messages.insert(0, ChatMessage(
        text: "❌ $msg",
        user: _gemini,
        createdAt: DateTime.now()
    )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGrey,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: DashChat(
                currentUser: _user,
                onSend: _sendMessage,
                messages: _messages,
                // Hata veren 'enabled' kaldırıldı, v3 uyumlu hale getirildi
                inputOptions: const InputOptions(
                  inputDecoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                  ),
                ),
                messageOptions: _buildMessageOptions(),
              ),
            ),
          ),
          _buildQuickReplyBar(),
          _buildCustomInputArea(),
        ],
      ),
    );
  }

  // --- UI Bileşenleri ---

  AppBar _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: bgGrey,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new, color: primaryGreen, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        children: [
          Text("Rain AI", style: TextStyle(color: primaryGreen, fontWeight: FontWeight.w900, fontSize: 18)),
          const Text("Ziraat Mühendisi", style: TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
      centerTitle: true,
    );
  }

  Widget _buildQuickReplyBar() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: _quickReplies.length,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: ActionChip(
            label: Text(_quickReplies[index]),
            labelStyle: TextStyle(color: primaryGreen, fontSize: 12, fontWeight: FontWeight.bold),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: accentGreen.withOpacity(0.2))
            ),
            onPressed: () => _sendMessage(ChatMessage(
                text: _quickReplies[index],
                user: _user,
                createdAt: DateTime.now()
            )),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.add_photo_alternate_outlined, color: accentGreen),
            onPressed: () {},
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(color: bgGrey, borderRadius: BorderRadius.circular(25)),
              child: TextField(
                controller: _inputController,
                decoration: const InputDecoration(hintText: "Bir şeyler yazın...", border: InputBorder.none),
                onSubmitted: (val) => _handleSend(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _handleSend,
            child: CircleAvatar(
              backgroundColor: primaryGreen,
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  void _handleSend() {
    if (_inputController.text.trim().isNotEmpty) {
      _sendMessage(ChatMessage(
        text: _inputController.text.trim(),
        user: _user,
        createdAt: DateTime.now(),
      ));
      _inputController.clear();
    }
  }

  MessageOptions _buildMessageOptions() {
    return MessageOptions(
      currentUserContainerColor: primaryGreen,
      containerColor: bgGrey,
      currentUserTextColor: Colors.white,
      messageDecorationBuilder: (ChatMessage msg, ChatMessage? prev, ChatMessage? next) {
        bool isUser = msg.user.id == _user.id;
        return BoxDecoration(
          color: isUser ? primaryGreen : bgGrey,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 2),
            bottomRight: Radius.circular(isUser ? 2 : 18),
          ),
        );
      },
    );
  }
}