// import 'package:flutter/material.dart';
// import 'package:pesums/perfectDownloader/iface.dart';
// import 'package:pesums/perfectDownloader/perfectdownloader.dart';

// class AddFile extends StatefulWidget {
//   final DownloadingModel downloadingmodel;
//   final PerfectDownloader downloadingdb;

//   const AddFile({super.key, required this.downloadingmodel, required this.downloadingdb});

//   @override
//   State<AddFile> createState() => _AddFileState();
// }

// class _AddFileState extends State<AddFile> {
//   final PerfectDownloader downloaderfiletesting = PerfectDownloader();

//   final FocusNode _focusNode = FocusNode();
//   final TextEditingController idController = TextEditingController();
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController uRLController = TextEditingController();
//   final TextEditingController progress = TextEditingController();
//   final TextEditingController filesize = TextEditingController();
//   final TextEditingController filepath = TextEditingController();
//   final TextEditingController dowloadedsize = TextEditingController();
//   final TextEditingController pause = TextEditingController();
//   final TextEditingController resume = TextEditingController();
//   final TextEditingController cancle = TextEditingController();
//   final TextEditingController retry = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     //

//     idController.text = '${widget.downloadingmodel.id}';
//     nameController.text = widget.downloadingmodel.perderFileName;
//     uRLController.text = widget.downloadingmodel.perderUrl;
//     nameController.text = widget.downloadingmodel.perderProgress;
//     nameController.text = widget.downloadingmodel.perderFileSize;
//     nameController.text = widget.downloadingmodel.perderDownloadedSize;
//     nameController.text = widget.downloadingmodel.perderPause;
//     nameController.text = widget.downloadingmodel.perderResume;
//     nameController.text = widget.downloadingmodel.perderCancle;
//     nameController.text = widget.downloadingmodel.perderRetry;
//     //
//     return Scaffold(
//         appBar: AppBar(
//           title: const Text('Update Employee'),
//           centerTitle: true,
//         ),
//         body: SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Column(
//               children: [
//                 const SizedBox(height: 10),
//                 // Emp Id
                // TextField(
                //   controller: idController,
                //   focusNode: _focusNode,
                //   keyboardType: TextInputType.number,
                //   decoration: const InputDecoration(
                //     hintText: 'Tab Id',
                //     border: OutlineInputBorder(),
                //   ),
                // ),
                // const SizedBox(height: 10),
                // TextField(
                //   controller: nameController,
                //   decoration: const InputDecoration(
                //     hintText: 'Website Title',
                //     border: OutlineInputBorder(),
                //   ),
                // ),
                // const SizedBox(height: 10),
                // TextField(
                //   maxLines: 1,
                //   controller: uRLController,
                //   decoration: const InputDecoration(
                //     hintText: 'Website Url',
                //     border: OutlineInputBorder(),
                //   ),
                // ),
                // const SizedBox(height: 10),
                // TextField(
                //   controller: progress,
                //   focusNode: _focusNode,
                //   keyboardType: TextInputType.number,
                //   decoration: const InputDecoration(
                //     hintText: 'progress',
                //     border: OutlineInputBorder(),
                //   ),
                // ),
                // const SizedBox(height: 10),
                // TextField(
                //   controller: filesize,
                //   decoration: const InputDecoration(
                //     hintText: 'filesize',
                //     border: OutlineInputBorder(),
                //   ),
                // ),
                // const SizedBox(height: 10),
                // TextField(
                //   maxLines: 1,
                //   controller: filepath,
                //   decoration: const InputDecoration(
                //     hintText: 'filepath',
                //     border: OutlineInputBorder(),
                //   ),
                // ),
                // const SizedBox(height: 10),

                // TextField(
                //   controller: dowloadedsize,
                //   focusNode: _focusNode,
                //   keyboardType: TextInputType.number,
                //   decoration: const InputDecoration(
                //     hintText: 'dowloadedsize',
                //     border: OutlineInputBorder(),
                //   ),
                // ),
                // const SizedBox(height: 10),
                // TextField(
                //   controller: pause,
                //   decoration: const InputDecoration(
                //     hintText: 'pause',
                //     border: OutlineInputBorder(),
                //   ),
                // ),
                // const SizedBox(height: 10),
                // TextField(
                //   maxLines: 1,
                //   controller: resume,
                //   decoration: const InputDecoration(
                //     hintText: 'resume',
                //     border: OutlineInputBorder(),
                //   ),
                // ),
                // const SizedBox(height: 10),

                // TextField(
                //   maxLines: 1,
                //   controller: cancle,
                //   decoration: const InputDecoration(
                //     hintText: 'cancle',
                //     border: OutlineInputBorder(),
                //   ),
                // ),
                // const SizedBox(height: 10),

                // TextField(
                //   maxLines: 1,
                //   controller: retry,
                //   decoration: const InputDecoration(
                //     hintText: 'retry',
                //     border: OutlineInputBorder(),
                //   ),
                // ),
//                 const SizedBox(height: 10),

//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     ElevatedButton(
//                         onPressed: () async {
//                           DownloadingModel file = DownloadingModel(
//                             perderFileName: nameController.text,
//                             perderProgress: progress.text,
//                             perderUrl: uRLController.text,
//                             perderFileSize: filesize.text,
//                             perderFilePath: filepath.text,
//                             perderDownloadedSize: dowloadedsize.text,
//                             perderPause: pause.text,
//                             perderResume: resume.text,
//                             perderCancle: cancle.text,
//                             perderRetry: retry.text,
//                           );
//                          downloaderfiletesting.updateEmp(file);
                         
//                              Navigator.push(
//                                                     context,
//                                                     PageRouteBuilder(
//                                                       pageBuilder:
//                                                           (context, _, __) =>
//                                                               Ifaceloader(),
//                                                       transitionDuration:
//                                                           Duration.zero,
//                                                     ),
//                                                   );
                         
//                         },
//                         child: const Text('Update')),
//                   ],
//                 )
//               ],
//             ),
//           ),
//         ));
//   }
// }

















// class AddEmployee extends StatefulWidget {

//   const AddEmployee({super.key});

//   @override
//   State<AddEmployee> createState() => _AddEmployeeState();
// }

// class _AddEmployeeState extends State<AddEmployee> {


//   bool isFico = false;
//   final FocusNode _focusNode = FocusNode();
//   final TextEditingController idController = TextEditingController();
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController uRLController = TextEditingController();
//   final TextEditingController progress = TextEditingController();
//   final TextEditingController filesize = TextEditingController();
//   final TextEditingController filepath = TextEditingController();
//   final TextEditingController dowloadedsize = TextEditingController();
//   final TextEditingController pause = TextEditingController();
//   final TextEditingController resume = TextEditingController();
//   final TextEditingController cancle = TextEditingController();
//   final TextEditingController retry = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Add Tab'),
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: Column(
//             children: [
//               const SizedBox(height: 10),
          



              
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [



//                   ElevatedButton(
//                       onPressed: () async {
                       
//                         await dbManager.myDatabaseTabsms.insertEmp();
//                       },
//                       child: const Text('Add')),






//                   // ElevatedButton(
//                   //     style: ElevatedButton.styleFrom(
//                   //         backgroundColor: Colors.blueGrey),
//                   //     onPressed: () {
//                   //       //
//                   //       idController.text = '';
//                   //       nameController.text = '';
//                   //       uRLController.text = '';
//                   //       isFico = false;
//                   //       setState(() {});
//                   //       _focusNode.requestFocus();
//                   //       //
//                   //     },
//                   //     child: const Text('Reset')),
//                 ],
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
