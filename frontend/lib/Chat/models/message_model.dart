import 'package:equatable/equatable.dart';

class MessageModel extends Equatable {
  final String id;
  final String text;
  final DateTime date;
  final bool isSentByMe;
  final MessageType type;
  final MessageStatus status;

  const MessageModel({
    required this.id,
    required this.text,
    required this.date,
    required this.isSentByMe,
    this.type = MessageType.text,
    this.status = MessageStatus.sent,
  });

  MessageModel copyWith({
    String? id,
    String? text,
    DateTime? date,
    bool? isSentByMe,
    MessageType? type,
    MessageStatus? status,
  }) {
    return MessageModel(
      id: id ?? this.id,
      text: text ?? this.text,
      date: date ?? this.date,
      isSentByMe: isSentByMe ?? this.isSentByMe,
      type: type ?? this.type,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [id, text, date, isSentByMe, type, status];
}

enum MessageType {
  text,
  image,
  file,
}

enum MessageStatus {
  sending,
  sent,
  delivered,
  read,
  failed,
}
