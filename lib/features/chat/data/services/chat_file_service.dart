import '../../../../core/storage/local_file_storage.dart';
import '../models/chat_message.dart';

/// Service penyimpanan internal riwayat chat admin ke file JSON (`myummy_chat.json`).
class ChatFileService {
  static const String fileName = 'myummy_chat.json';

  static Future<List<ChatMessage>> loadMessages() async {
    final list = await LocalFileStorage.readJsonList(fileName);
    return list.map(ChatMessage.fromJson).toList();
  }

  static Future<void> saveMessages(List<ChatMessage> messages) async {
    await LocalFileStorage.writeJsonList(
      fileName,
      messages.map((m) => m.toJson()).toList(),
    );
  }

  static Future<void> clearMessages() async {
    await LocalFileStorage.deleteFile(fileName);
  }
}
