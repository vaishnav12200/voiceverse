class HistoryItem {
  final String id;
  final String text;
  final String type;
  final DateTime timestamp;
  
  HistoryItem({
    required this.id,
    required this.text,
    required this.type,
    required this.timestamp,
  });
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'type': type,
    'timestamp': timestamp.toIso8601String(),
  };
  
  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
    id: json['id'],
    text: json['text'],
    type: json['type'],
    timestamp: DateTime.parse(json['timestamp']),
  );
}
