
// ignore_for_file: file_names


PrivateTabsmd toPrivateTabsmd(Map<String, Object?> map) => PrivateTabsmd.toEmp(map);

class PrivateTabsmd {
   final int?id;
  
  final String tabsName;
  final String tabsUrl;
  final String tabsLoadedpage;
  final String favico;
  PrivateTabsmd(
      {
    this.id,
      required this.tabsName,
      required this.tabsLoadedpage,
      required this.tabsUrl,
      required this.favico});

  // convert to Map
  Map<String, dynamic> toMap() => {
        if (id != null) "id": id,
        "name": tabsName,
        "url": tabsUrl,
        "loadedpage": tabsLoadedpage,
        "favico": favico,
      };
  // convert Map to PrivateTabsmd
  factory PrivateTabsmd.toEmp(Map<String, dynamic> map) => PrivateTabsmd(
    id: map["id"],
      tabsName: map["name"],
      tabsLoadedpage: map["loadedpage"],
      tabsUrl: map["url"],
      favico: map["favico"],
      );
}
