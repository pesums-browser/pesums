// ignore_for_file: file_names

import 'dart:typed_data';
Tabsms toTabsms(Map<String, Object?> map) => Tabsms.toEmp(map);

class Tabsms {
  final int? id;
  final String tabsName;
  final String tabsUrl;
  final Uint8List? tabsLoadedpage;
  final Uint8List? favico;

  Tabsms({
    this.id,
    required this.tabsName,
    required this.tabsUrl,
    required this.tabsLoadedpage,
    required this.favico,
  });

  // convert to Map
  Map<String, dynamic> toMap() => {
        if (id != null) "id": id,
        "name": tabsName,
        "url": tabsUrl,
        "loadedpage": tabsLoadedpage,
        "favico": favico,
      };

  // convert Map to Tabsms
factory Tabsms.toEmp(Map<String, dynamic> map) => Tabsms(
  id: map["id"],
  tabsName: map["name"].toString(),
  tabsUrl: map["url"].toString(),
  tabsLoadedpage: map["loadedpage"],
  favico: map["favico"],
);
}



