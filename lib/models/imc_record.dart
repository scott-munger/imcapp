class ImcRecord {
  final int? id;
  final int userId;
  final double weight;
  final double height;
  final int age;
  final double imc;
  final String category;
  final String? createdAt;

  ImcRecord({
    this.id,
    required this.userId,
    required this.weight,
    required this.height,
    required this.age,
    required this.imc,
    required this.category,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'weight': weight,
      'height': height,
      'age': age,
      'imc': imc,
      'category': category,
      'created_at': createdAt,
    };
  }

  static ImcRecord fromMap(Map<String, dynamic> map) {
    return ImcRecord(
      id: map['id'],
      userId: map['user_id'],
      weight: map['weight'],
      height: map['height'],
      age: map['age'],
      imc: map['imc'],
      category: map['category'],
      createdAt: map['created_at'],
    );
  }
}
