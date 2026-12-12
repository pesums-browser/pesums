// ignore_for_file: file_names

import 'dart:typed_data';

RecentsrxModel toRecentsrxModel(Map<String, Object?> map) =>
    RecentsrxModel.toEmp(map);

class RecentsrxModel {
  final int? id;
  final String rsscSearchText;
  final String rsscWebUrl;
  final Uint8List? rsscWebIco;


  RecentsrxModel({
    this.id,
    required this.rsscWebUrl,
    required this.rsscSearchText,
    required this.rsscWebIco,
  });

  // Convert to Map (For DB operations)
  Map<String, dynamic> toMap() => {
        if (id != null) "id": id,
        "searchtext": rsscSearchText,
        "weburl": rsscWebUrl,
        "webico": rsscWebIco,
      };

  // Convert Map to RecentsrxModel
  factory RecentsrxModel.toEmp(Map<String, dynamic> map) => RecentsrxModel(
        id: map["id"] as int?,
        rsscSearchText: map["searchtext"] as String,
        rsscWebUrl: map["weburl"] as String,
  rsscWebIco: map["webico"],

      );

  // JSON Serialization (for API use)
  Map<String, dynamic> toJson() => toMap();

  factory RecentsrxModel.fromJson(Map<String, dynamic> json) =>
      RecentsrxModel.toEmp(json);

  // Copy method for modifying fields
  RecentsrxModel copyWith(
      {int? id, String? rsscSearchText, String? rsscWebUrl, Uint8List? rsscWebIco}) {
    return RecentsrxModel(
      id: id ?? this.id,
      rsscSearchText: rsscSearchText ?? this.rsscSearchText,
      rsscWebUrl: rsscWebUrl ?? this.rsscWebUrl,
      rsscWebIco: rsscWebIco ?? this.rsscWebIco,
    );
  }
}
