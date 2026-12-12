// ignore_for_file: file_names

import 'dart:typed_data';

class Historymodel {
  final int? id;
  final String hstryName;
  final String hstryUrl;
  final Uint8List? favico;
  final int? timestamp;

  Historymodel({
    this.id,
    required this.hstryName,
    required this.hstryUrl,
    required this.favico,
    this.timestamp,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) "id": id,
        "name": hstryName,
        "url": hstryUrl,
        "favico": favico,
        "timestamp": timestamp ?? DateTime.now().millisecondsSinceEpoch,
      };

  factory Historymodel.toEmp(Map<String, dynamic> map) => Historymodel(
        id: map["id"] as int?,
        hstryName: map["name"] as String,
        hstryUrl: map["url"] as String,
        favico: map["favico"] as Uint8List?,
        timestamp: map["timestamp"] as int?,
      );
}