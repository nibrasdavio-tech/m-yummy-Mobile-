class ChatMessage {
  final String id;
  final String text;
  final String time;
  final bool isSender;
  final bool isRead;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.time,
    required this.isSender,
    this.isRead = true,
  });

  ChatMessage copyWith({
    String? id,
    String? text,
    String? time,
    bool? isSender,
    bool? isRead,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      time: time ?? this.time,
      isSender: isSender ?? this.isSender,
      isRead: isRead ?? this.isRead,
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      isSender: json['isSender'] == true,
      isRead: json['isRead'] != false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'time': time,
      'isSender': isSender,
      'isRead': isRead,
    };
  }
}
