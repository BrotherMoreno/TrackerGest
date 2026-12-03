class Business {
  final int? id;
  final String name;
  final int colorIndex;

  const Business({this.id, required this.name, this.colorIndex = 0});

  Business copyWith({String? name, int? colorIndex}) =>
      Business(id: id, name: name ?? this.name, colorIndex: colorIndex ?? this.colorIndex);

  Map<String, Object?> toMap() => {'id': id, 'name': name, 'color_index': colorIndex};

  factory Business.fromMap(Map<String, Object?> m) => Business(
        id: m['id'] as int?,
        name: m['name'] as String,
        colorIndex: (m['color_index'] as int?) ?? 0,
      );
}

/// Valor especial para "Todos los negocios" en los selectores.
const allBusinesses = Business(id: -1, name: 'Todos los negocios');
