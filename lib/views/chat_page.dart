import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ChatMessage {
  final String text;
  final String time;
  final bool isMe;

  ChatMessage({required this.text, required this.time, required this.isMe});
}

class ChatPage extends StatefulWidget {
  final String chatUser;
  const ChatPage({super.key, required this.chatUser});

  @override
  State<ChatPage> createState() => _ChatPageState();
}


class _ChatPageState extends State<ChatPage> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Fungsi untuk mendapatkan balasan otomatis berdasarkan pesan
  String _getAutoReply(String userMessage) {
    String lowerMessage = userMessage.toLowerCase().trim();

    // Sapaan
    if (lowerMessage.contains('halo') ||
        lowerMessage.contains('hai') ||
        lowerMessage.contains('hello') ||
        lowerMessage.contains('hi')) {
      return 'Halo! Selamat datang di Corner Garage. Ada yang bisa kami bantu untuk layanan repaint kendaraan Anda?';
    }
    // Pertanyaan kabar
    else if (lowerMessage.contains('apa kabar') ||
        lowerMessage.contains('kabar') ||
        lowerMessage.contains('how are you')) {
      return 'Kami baik, terima kasih! Ada kendaraan yang ingin kami bantu repaint?';
    }
    // Terima kasih
    else if (lowerMessage.contains('terima kasih') ||
        lowerMessage.contains('thanks') ||
        lowerMessage.contains('thank you') ||
        lowerMessage.contains('makasih')) {
      return 'Sama-sama! Senang bisa membantu kendaraan Anda tampil keren! 😊';
    }
    // Pertanyaan layanan repaint
    else if (lowerMessage.contains('repaint') ||
        lowerMessage.contains('cat') ||
        lowerMessage.contains('warna') ||
        lowerMessage.contains('lukis')) {
      return 'Kami menyediakan layanan repaint lengkap untuk:\n🚗 Mobil: Rp 2.000.000 - 5.000.000\n🏍️ Motor: Rp 500.000 - 1.500.000\n⛑️ Helm: Rp 150.000 - 500.000\n🛴 Skuter: Rp 400.000 - 1.000.000\n🚚 Pick-up/Box: Rp 3.000.000 - 7.000.000';
    }
    // Pertanyaan harga
    else if (lowerMessage.contains('harga') ||
        lowerMessage.contains('biaya') ||
        lowerMessage.contains('price') ||
        lowerMessage.contains('berapa')) {
      return 'Untuk harga repaint motor:\n• Standard: Rp 500.000\n• Custom Design: Rp 800.000 - 1.500.000\n• Airbrush: Rp 1.000.000 - 2.500.000\nHarga sudah termasuk bahan dan jasa.';
    }
    // Pertanyaan lokasi
    else if (lowerMessage.contains('lokasi') ||
        lowerMessage.contains('alamat') ||
        lowerMessage.contains('location')) {
      return 'Kami berlokasi di Pertokoan Cemara, Jl. Cemara No.1, Bugul Lor, Kec. Panggungrejo, Kota Pasuruan, Jawa Timur 67129. Buka setiap hari dari jam 08:00 - 20:00 WIB. Bisa langsung datang atau booking online dulu.';
    }
    // Pertanyaan jam operasional
    else if (lowerMessage.contains('jam') ||
        lowerMessage.contains('buka') ||
        lowerMessage.contains('tutup') ||
        lowerMessage.contains('operasional')) {
      return 'Corner Garage buka:\n• Senin - Sabtu: 08:00 - 20:00 WIB\n• Minggu: 09:00 - 18:00 WIB\nKami tetap melayani di hari libur nasional.';
    }
    // Pertanyaan tentang lama pengerjaan
    else if (lowerMessage.contains('lama') ||
        lowerMessage.contains('selesai') ||
        lowerMessage.contains('berapa hari')) {
      return 'Estimasi pengerjaan repaint:\n• Standard: 2-3 hari\n• Custom Design: 4-6 hari\n• Airbrush Detail: 7-10 hari\nTergantung tingkat kesulitan design.';
    }
    // Pertanyaan tentang warranty
    else if (lowerMessage.contains('garansi') ||
        lowerMessage.contains('warranty') ||
        lowerMessage.contains('jaminan')) {
      return 'Kami memberikan garansi 6 bulan untuk cat yang pecah/mengelupas. Garansi tidak berlaku untuk kerusakan akibat benturan atau kecelakaan.';
    }
    // Pertanyaan tentang motor yang bisa dilayani
    else if (lowerMessage.contains('motor') ||
        lowerMessage.contains('jenis') ||
        lowerMessage.contains('merek')) {
      return 'Kami melayani semua jenis motor:\n• Bebek (Honda, Yamaha, Suzuki)\n• Matic (Honda, Yamaha, Piaggio)\n• Sport (Kawasaki, Honda, Yamaha)\n• Motor custom/klasik juga bisa!';
    }
    // Salam perpisahan
    else if (lowerMessage.contains('bye') ||
        lowerMessage.contains('dadah') ||
        lowerMessage.contains('sampai jumpa') ||
        lowerMessage.contains('see you')) {
      return 'Sampai jumpa di Corner Garage! Motor Anda akan tampil keren dengan warna baru! 🏍️🎨👋';
    }
    // Ya/Tidak
    else if (lowerMessage == 'ya' ||
        lowerMessage == 'yes' ||
        lowerMessage == 'iy') {
      return 'Baik! Ada lagi yang ingin ditanyakan tentang layanan repaint  kami?';
    } else if (lowerMessage == 'tidak' ||
        lowerMessage == 'no' ||
        lowerMessage == 'nggak') {
      return 'Oke, tidak masalah. Jika ada yang perlu ditanyakan tentang repaint , silakan chat lagi ya!';
    }
    // Pertanyaan tentang booking
    else if (lowerMessage.contains('booking') ||
        lowerMessage.contains('janji') ||
        lowerMessage.contains('reservasi')) {
      return 'Anda bisa booking online melalui website kami atau langsung datang ke workshop. Untuk booking online, kami meminta DP 20% dari total harga.';
    }
    // Pertanyaan tentang discount/promo
    else if (lowerMessage.contains('promo') ||
        lowerMessage.contains('diskon') ||
        lowerMessage.contains('discount')) {
      return 'Sedang ada promo!\n🎉 Repaint + Decal = Rp 700.000 (hemat Rp 200.000)\n🎉 Repaint 3 motor gratis 1 motor standard!\nPromo berlaku sampai akhir bulan ini.';
    }
    // Balasan default jika tidak ada yang cocok
    else {
      return 'Terima kasih telah menghubungi Corner Garage. Untuk informasi lebih lengkap tentang layanan repaint, silakan sebutkan apa yang Anda butuhkan atau langsung kunjungi workshop kami di Pertokoan Cemara, Jl. Cemara No.1, Bugul Lor, Kec. Panggungrejo, Kota Pasuruan, Jawa Timur 67129.';
    }
  }

  void _handleSubmitted(String text) {
    _textController.clear();
    if (text.trim().isEmpty) {
      return;
    }

    final String currentTime = DateFormat('HH:mm').format(DateTime.now());

    // Tambahkan pesan pengguna
    final userMessage = ChatMessage(text: text, time: currentTime, isMe: true);

    setState(() {
      _messages.insert(0, userMessage);
    });

    // Scroll ke bottom
    _scrollToBottom();

    // Simulasi delay untuk balasan otomatis (agar terlihat natural)
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        final String replyTime = DateFormat('HH:mm').format(DateTime.now());

        // Dapatkan balasan otomatis
        String replyText = _getAutoReply(text);

        final autoReply = ChatMessage(
          text: replyText,
          time: replyTime,
          isMe: false,
        );

        setState(() {
          _messages.insert(0, autoReply);
        });

        // Scroll ke bottom setelah balasan
        _scrollToBottom();
      }
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _scrollController.animateTo(
          _scrollController.position.minScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          widget.chatUser,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : Colors.black87,
          ),
          onPressed: () => Get.offNamed('/home'),
        ),
        actions: [
          // Info icon untuk menampilkan informasi chat
          IconButton(
            icon: Icon(
              Icons.info_outline,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            onPressed: () => _showChatInfo(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue.withValues(alpha: 0.1),
                  child: Icon(Icons.motorcycle, color: Colors.blue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Corner Garage Support',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Online - Siap membantu motor Anda',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Chat messages area
          Expanded(
            child:
                _messages.isEmpty
                    ? _buildEmptyChat(context, isDark)
                    : ListView.builder(
                      controller: _scrollController,
                      reverse: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final message = _messages[index];
                        return ChatBubble(
                          isMe: message.isMe,
                          message: message.text,
                          time: message.time,
                          isDark: isDark,
                        );
                      },
                    ),
          ),

          // Message input area
          _buildMessageInputArea(context, isDark),
        ],
      ),
    );
  }

  Widget _buildEmptyChat(BuildContext context, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.motorcycle_outlined,
            size: 80,
            color: isDark ? Colors.white38 : Colors.grey.shade400,
          ),
          const SizedBox(height: 20),
          Text(
            'Mulai Chat dengan Corner Garage',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tanyakan tentang layanan repaint ',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white54 : Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '💡 Tip: Tanya "harga repaint" untuk info harga',
              style: TextStyle(
                fontSize: 12,
                color: Colors.blue,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInputArea(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color:
                      isDark ? const Color(0xFF2D2D2D) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TextField(
                  controller: _textController,
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Tulis pesan...',
                    hintStyle: TextStyle(
                      color: isDark ? Colors.white54 : Colors.grey.shade500,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  onSubmitted: _handleSubmitted,
                ),
              ),
            ),
            const SizedBox(width: 12),
            CircleAvatar(
              backgroundColor: Theme.of(context).primaryColor,
              radius: 24,
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white),
                onPressed: () => _handleSubmitted(_textController.text),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showChatInfo(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Get.dialog(
      AlertDialog(
        title: const Text('Info Chat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.business, size: 20, color: Colors.blue),
                const SizedBox(width: 8),
                Text('Corner Garage Repaint '),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Layanan:'),
            const SizedBox(height: 4),
            Text('• Standard Repaint'),
            Text('• Custom Design'),
            Text('• Airbrush Art'),
            Text('• Decal Sticker'),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.red),
                const SizedBox(width: 4),
                Flexible(child: Text('Pertokoan Cemara, Jl. Cemara No.1, Bugul Lor, Kec. Panggungrejo, Kota Pasuruan, Jawa Timur 67129')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.phone, size: 16, color: Colors.green),
                const SizedBox(width: 4),
                Text('0812-3456-7890'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: Colors.orange),
                const SizedBox(width: 4),
                Text('08:00 - 20:00 WIB'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}

class ChatBubble extends StatelessWidget {
  final bool isMe;
  final String message;
  final String time;
  final bool isDark;

  const ChatBubble({
    super.key,
    required this.isMe,
    required this.message,
    required this.time,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue.withValues(alpha: 0.1),
              child: Icon(Icons.motorcycle, size: 16, color: Colors.blue),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color:
                        isMe
                            ? Theme.of(context).primaryColor
                            : isDark
                            ? const Color(0xFF2D2D2D)
                            : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft:
                          isMe
                              ? const Radius.circular(20)
                              : const Radius.circular(4),
                      bottomRight:
                          isMe
                              ? const Radius.circular(4)
                              : const Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message,
                        style: TextStyle(
                          color:
                              isMe
                                  ? Colors.white
                                  : (isDark ? Colors.white : Colors.black87),
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            time,
                            style: TextStyle(
                              color:
                                  isMe
                                      ? Colors.white.withValues(alpha: 0.8)
                                      : (isDark
                                          ? Colors.white54
                                          : Colors.black54),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (isMe) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.done_all,
                              size: 12,
                              color: Colors.white70,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 8),
            // Add status indicator for sent messages if needed
          ],
        ],
      ),
    );
  }
}
