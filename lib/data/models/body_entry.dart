/// A manually logged body check-in.
class BodyEntry {
  const BodyEntry({
    required this.id,
    required this.date,
    required this.weightKg,
    this.bodyFatPct,
    this.chestCm,
    this.waistCm,
    this.hipsCm,
    this.armCm,
    this.thighCm,
    this.isSample = false,
  });

  final String id;
  final DateTime date;
  final double weightKg;
  final double? bodyFatPct;
  final double? chestCm;
  final double? waistCm;
  final double? hipsCm;
  final double? armCm;
  final double? thighCm;
  final bool isSample;

  BodyEntry copyWith({
    double? weightKg,
    double? bodyFatPct,
    double? chestCm,
    double? waistCm,
    double? hipsCm,
    double? armCm,
    double? thighCm,
  }) {
    return BodyEntry(
      id: id,
      date: date,
      weightKg: weightKg ?? this.weightKg,
      bodyFatPct: bodyFatPct ?? this.bodyFatPct,
      chestCm: chestCm ?? this.chestCm,
      waistCm: waistCm ?? this.waistCm,
      hipsCm: hipsCm ?? this.hipsCm,
      armCm: armCm ?? this.armCm,
      thighCm: thighCm ?? this.thighCm,
      isSample: isSample,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'weightKg': weightKg,
        'bodyFatPct': bodyFatPct,
        'chestCm': chestCm,
        'waistCm': waistCm,
        'hipsCm': hipsCm,
        'armCm': armCm,
        'thighCm': thighCm,
        'isSample': isSample,
      };

  factory BodyEntry.fromJson(Map<String, dynamic> json) {
    return BodyEntry(
      id: json['id'] as String? ?? '',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 70,
      bodyFatPct: (json['bodyFatPct'] as num?)?.toDouble(),
      chestCm: (json['chestCm'] as num?)?.toDouble(),
      waistCm: (json['waistCm'] as num?)?.toDouble(),
      hipsCm: (json['hipsCm'] as num?)?.toDouble(),
      armCm: (json['armCm'] as num?)?.toDouble(),
      thighCm: (json['thighCm'] as num?)?.toDouble(),
      isSample: json['isSample'] as bool? ?? false,
    );
  }
}
