enum Direction { received, sent }

class YapePayment {
  final int? id;
  final int? businessId;
  final String name;
  final double amount;
  final DateTime dateTime;
  final String? operation;
  final Direction direction;
  final String? imagePath;
  final String rawText;

  YapePayment({
    this.id,
    this.businessId,
    required this.name,
    required this.amount,
    required this.dateTime,
    this.operation,
    this.direction = Direction.received,
    this.imagePath,
    this.rawText = '',
  });

  YapePayment copyWith({
    String? name,
    double? amount,
    DateTime? dateTime,
    Direction? direction,
    int? businessId,
    bool clearBusiness = false,
  }) =>
      YapePayment(
        id: id,
        businessId: clearBusiness ? null : (businessId ?? this.businessId),
        name: name ?? this.name,
        amount: amount ?? this.amount,
        dateTime: dateTime ?? this.dateTime,
        operation: operation,
        direction: direction ?? this.direction,
        imagePath: imagePath,
        rawText: rawText,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'business_id': businessId,
        'name': name,
        'amount': amount,
        'date_time': dateTime.toIso8601String(),
        'operation': operation,
        'direction': direction.name,
        'image_path': imagePath,
        'raw_text': rawText,
      };

  factory YapePayment.fromMap(Map<String, Object?> m) => YapePayment(
        id: m['id'] as int?,
        businessId: m['business_id'] as int?,
        name: m['name'] as String,
        amount: (m['amount'] as num).toDouble(),
        dateTime: DateTime.parse(m['date_time'] as String),
        operation: m['operation'] as String?,
        direction: Direction.values.byName(m['direction'] as String),
        imagePath: m['image_path'] as String?,
        rawText: (m['raw_text'] as String?) ?? '',
      );
}
