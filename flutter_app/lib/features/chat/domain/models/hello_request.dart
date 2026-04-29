import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../profile/domain/models/profile.dart';

part 'hello_request.freezed.dart';
part 'hello_request.g.dart';

enum HelloRequestStatus { pending, accepted, declined, expired }
enum MessageType { text, image, momentCard }

@freezed
class HelloRequest with _$HelloRequest {
  const factory HelloRequest({
    required String id,
    required String senderId,
    required String receiverId,
    String? detectionId,
    @Default(HelloRequestStatus.pending) HelloRequestStatus status,
    @Default('') String message,
    DateTime? createdAt,
    DateTime? respondedAt,
    DateTime? expiresAt,
    // Joined
    Profile? sender,
  }) = _HelloRequest;

  factory HelloRequest.fromJson(Map<String, dynamic> json) =>
      _$HelloRequestFromJson(json);
}

@freezed
class Conversation with _$Conversation {
  const factory Conversation({
    required String id,
    String? helloRequestId,
    required String userA,
    required String userB,
    @Default(true) bool isActive,
    DateTime? lastMessageAt,
    DateTime? createdAt,
    // Joined
    Profile? otherUser,
    Message? lastMessage,
  }) = _Conversation;

  factory Conversation.fromJson(Map<String, dynamic> json) =>
      _$ConversationFromJson(json);
}

@freezed
class Message with _$Message {
  const factory Message({
    required String id,
    required String conversationId,
    required String senderId,
    required String contentEncrypted,
    required String contentIv,
    @Default(MessageType.text) MessageType messageType,
    @Default(false) bool isRead,
    DateTime? createdAt,
    // Client-side decrypted
    String? content,
  }) = _Message;

  factory Message.fromJson(Map<String, dynamic> json) =>
      _$MessageFromJson(json);
}
