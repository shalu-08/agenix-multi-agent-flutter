import 'package:agenix/agenix.dart';

class InMemoryDataStore extends DataStore {
  final Map<String, List<AgentMessage>> _messages = {};

  @override
  Future<void> saveMessage(String convoId, AgentMessage msg, {Object? metaData}) async {
    _messages.putIfAbsent(convoId, () => []);
    _messages[convoId]!.add(msg);
  }

  @override
  Future<List<AgentMessage>> getMessages(String conversationId, {Object? metaData}) async {
    return _messages[conversationId] ?? [];
  }

  @override
  Future<void> deleteConversation(String conversationId, {Object? metaData}) async {
    _messages.remove(conversationId);
  }

  @override
  Future<List<Conversation>> getConversations(String convoId, {Object? metaData}) async {
    return _messages.entries.map((e) {
      final lastMsg = e.value.isNotEmpty ? e.value.last : null;
      return Conversation(
        lastMessage: lastMsg?.content ?? '',
        lastMessageTime: lastMsg?.generatedAt ?? DateTime.now(),
        conversationId: e.key,
      );
    }).toList();
  }
}
