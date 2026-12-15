enum PendingEntryType { delivery, payment }

class PendingEntry {
  const PendingEntry({
    required this.id,
    required this.type,
    required this.createdBy,
    required this.queuedAt,
    required this.payload,
  });

  final String id;
  final PendingEntryType type;
  final String createdBy;
  final DateTime queuedAt;
  final Map<String, dynamic> payload;

  Map<String, Object?> toMap() => {
    'id': id,
    'type': type.name,
    'created_by': createdBy,
    'queued_at': queuedAt.toUtc().toIso8601String(),
    'payload': payload,
  };

  factory PendingEntry.fromMap(Object? value) {
    if (value is! Map) {
      throw const FormatException('Invalid saved entry.');
    }
    final map = Map<String, dynamic>.from(value);
    final id = map['id'];
    final typeName = map['type'];
    final createdBy = map['created_by'];
    final queuedAtValue = map['queued_at'];
    final payloadValue = map['payload'];
    if (id is! String ||
        id.isEmpty ||
        createdBy is! String ||
        createdBy.isEmpty ||
        typeName is! String ||
        queuedAtValue is! String ||
        payloadValue is! Map) {
      throw const FormatException('Invalid saved entry fields.');
    }

    final PendingEntryType? type = switch (typeName) {
      'delivery' => PendingEntryType.delivery,
      'payment' => PendingEntryType.payment,
      _ => null,
    };
    if (type == null) {
      throw const FormatException('Invalid saved entry type.');
    }

    final payload = Map<String, dynamic>.from(payloadValue);
    if (payload['id'] != id) {
      throw const FormatException('Saved entry identifier does not match.');
    }

    final queuedAt = DateTime.tryParse(queuedAtValue);
    if (queuedAt == null) {
      throw const FormatException('Invalid saved entry date.');
    }

    return PendingEntry(
      id: id,
      type: type,
      createdBy: createdBy,
      queuedAt: queuedAt,
      payload: payload,
    );
  }
}
