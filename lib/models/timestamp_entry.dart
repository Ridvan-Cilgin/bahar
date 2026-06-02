class TimestampEntry {
  final int id;
  final DateTime timestamp;

  TimestampEntry({required this.id, required this.timestamp});

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.millisecondsSinceEpoch,
  };

  factory TimestampEntry.fromJson(Map<String, dynamic> json) => TimestampEntry(
    id: json['id'],
    timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
  );
}
