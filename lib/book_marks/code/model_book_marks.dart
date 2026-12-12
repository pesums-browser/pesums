import 'dart:typed_data';

/// Convenience top-level helper, kept for backward compatibility with any
/// existing call sites using `toBookmark(map)` instead of `Bookmark.toEmp`.
Bookmark toBookmark(Map<String, Object?> map) => Bookmark.toEmp(map);

class Bookmark {
  final int? id;
  final String name;
  final String url;
  final Uint8List? favico;

  const Bookmark({
    this.id,
    required this.name,
    required this.url,
    this.favico,
  });

  /// Convert to a Map suitable for sqflite insert/update.
  /// `id` is omitted when null so AUTOINCREMENT can assign it on insert.
  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'url': url,
        'favico': favico,
      };

  /// Convert a raw DB row Map back into a Bookmark.
  factory Bookmark.toEmp(Map<String, Object?> map) => Bookmark(
        id: map['id'] as int?,
        name: map['name'] as String? ?? '',
        url: map['url'] as String? ?? '',
        favico: map['favico'] as Uint8List?,
      );

  Bookmark copyWith({
    int? id,
    String? name,
    String? url,
    Uint8List? favico,
  }) {
    return Bookmark(
      id: id ?? this.id,
      name: name ?? this.name,
      url: url ?? this.url,
      favico: favico ?? this.favico,
    );
  }
}