class Entry {
  final String id;
  final String title;
  final String text;
  final DateTime date;
  final List<String> tags;
  final String? imagePath;
  final bool isFav; // Keeping this final

  const Entry({
    required this.id,
    required this.title,
    required this.text,
    required this.date,
    this.tags = const [],
    this.imagePath,
    this.isFav = false, // Default to false
  });

  // --- Serialization ---
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'text': text,
      'date': date.toIso8601String(),
      'tags': tags,
      'imagePath': imagePath,
      'isFav': isFav
    };
  }

  factory Entry.fromJson(Map<String, dynamic> json) {
    return Entry(
      id: json['id'] as String,
      title: json['title'] as String,
      text: json['text'] as String,
      date: DateTime.parse(json['date'] as String),
      tags: List<String>.from(json['tags'] as List? ?? []),
      imagePath: json['imagePath'] as String?,
      isFav: json['isFav'] as bool? ?? false, // Added null safety check
    );
  }

  // --- The Fixed copyWith ---
  Entry copyWith({
    String? id,
    String? title,
    String? text,
    DateTime? date,
    List<String>? tags,
    String? imagePath,
    bool? isFav, // 1. Added this parameter
  }) {
    return Entry(
      id: id ?? this.id,
      title: title ?? this.title,
      text: text ?? this.text,
      date: date ?? this.date,
      tags: tags ?? this.tags,
      imagePath: imagePath ?? this.imagePath,
      isFav: isFav ?? this.isFav, // 2. Use the new value or the current one
    );
  }
}