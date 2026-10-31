enum MessageRole {
  user,
  assistant,
  system,
}

class ChatMessageModel {
  final String id;
  final MessageRole role;
  final String content;
  final List<String> relevantSnippets;
  final DateTime timestamp;
  final bool isStreaming;

  ChatMessageModel({
    required this.id,
    required this.role,
    required this.content,
    this.relevantSnippets = const [],
    DateTime? timestamp,
    this.isStreaming = false,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role.name,
    'content': content,
    'relevantSnippets': relevantSnippets,
    'timestamp': timestamp.toIso8601String(),
  };

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) => ChatMessageModel(
    id: json['id'] as String,
    role: MessageRole.values.firstWhere(
      (e) => e.name == json['role'],
      orElse: () => MessageRole.user,
    ),
    content: json['content'] as String? ?? '',
    relevantSnippets: (json['relevantSnippets'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    timestamp: json['timestamp'] != null
        ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
        : DateTime.now(),
  );

  ChatMessageModel copyWith({
    String? content,
    List<String>? relevantSnippets,
    bool? isStreaming,
  }) {
    return ChatMessageModel(
      id: id,
      role: role,
      content: content ?? this.content,
      relevantSnippets: relevantSnippets ?? this.relevantSnippets,
      timestamp: timestamp,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }
}
