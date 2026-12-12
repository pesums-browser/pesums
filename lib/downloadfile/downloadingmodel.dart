// ignore_for_file: file_names

DownloadingFileModel toDownloadingFileModel(Map<String, Object?> map) => DownloadingFileModel.toEmp(map);

class DownloadingFileModel {
  final int? id;
  final String fileName;
  final String fileHost;
  final String fileSize;
  final int fileProgress;
  final String fileDownloadedSize;
  final String filePath;
  late final bool isDownloaded;
  late final bool isPaused;
  DownloadingFileModel(
      {
 this.id,
    required this.fileName,
    required this.fileHost,
    required this.fileSize,
    required this.fileProgress,
    required this.fileDownloadedSize,
    required this.filePath,
    required this.isDownloaded,
    required this.isPaused,});

  // convert to Map
  Map<String, dynamic> toMap() => {
   if (id != null) "id": id,
    'fileName': fileName,
    'fileHost': fileHost,
      'fileSize': fileSize,
      'fileProgress': fileProgress,
      'fileDownloadedSize': fileDownloadedSize,
      'filePath': filePath,
      'isDownloaded': isDownloaded ? 1 : 0, // Store bool as int
      'isPaused': isPaused ? 1 : 0, // S
      };
  // convert Map to DownloadingFileModel
  factory DownloadingFileModel.toEmp(Map<String, dynamic> map) => DownloadingFileModel(
        id: map['id'],
      fileName: map['fileName'],
      fileHost: map['fileHost'],
      fileSize: map['fileSize'],
      fileProgress: map['fileProgress'],
      fileDownloadedSize: map['fileDownloadedSize'],
      filePath: map['filePath'],
      isDownloaded: map['isDownloaded'] == 1, // Convert int back to bool
      isPaused: map['isPaused'] == 1,
      );
}







