import 'package:equatable/equatable.dart';

enum SenderType { customer, salesman }

class ChatMessageEntity extends Equatable {
  final String id;
  final String quoteId;
  final String senderId;
  final SenderType senderType;
  final String message;
  final DateTime timestamp;

  const ChatMessageEntity({
    required this.id,
    required this.quoteId,
    required this.senderId,
    required this.senderType,
    required this.message,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [id, quoteId, senderId, senderType, message, timestamp];
}
