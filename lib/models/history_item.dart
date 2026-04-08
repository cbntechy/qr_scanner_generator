/// Data model representing a single scan or generation event.
///
/// Stored locally via shared_preferences as JSON.
class HistoryItem {
  final String id;
  final String data;            // The QR content (URL, text, Wi-Fi, …)
  final HistoryType type;       // scan or generation
  final DateTime timestamp;

  const HistoryItem({
    required this.id,
    required this.data,
    required this.type,
    required this.timestamp,
  });

  /// Serialise to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'id': id,
        'data': data,
        'type': type.name,
        'timestamp': timestamp.toIso8601String(),
      };

  /// Deserialise from a JSON map.
  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
        id: json['id'] as String,
        data: json['data'] as String,
        type: HistoryType.values.byName(json['type'] as String),
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

/// Whether the history entry came from a camera scan or manual generation.
enum HistoryType { scan, generation }
