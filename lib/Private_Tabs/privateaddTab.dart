// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:pesums/Tabs/databaseoTabs.dart';

// // ignore_for_file: file_names


// class PrivatetabsAdd extends StatefulWidget {

//   const PrivatetabsAdd({super.key});

//   @override
//   State<PrivatetabsAdd> createState() => _PrivatetabsAddState();
// }

// class _PrivatetabsAddState extends State<PrivatetabsAdd> {
//   TabsDatabase myDatabaseTabsms = Get.find();

//   bool isFico = false;
//   final FocusNode _focusNode = FocusNode();
//   final TextEditingController idController = TextEditingController();
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController uRLController = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Add private Tab'),
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: Column(
//             children: [
//               const SizedBox(height: 10),
//               // Emp Id
//               TextField(
//                 controller: idController,
//                 focusNode: _focusNode,
//                 keyboardType: TextInputType.number,
//                 decoration: const InputDecoration(
//                   hintText: 'Tab Id',
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//               const SizedBox(height: 10),
//               // Emp Name
//               TextField(
     
//                 controller: nameController,
//                 decoration: const InputDecoration(
//                   hintText: 'Website Title',
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//               const SizedBox(height: 10),
//               TextField(
//                 maxLines: 1,
//                            onChanged: (value) async {
//                   // if (value.contains('https')) {
//                     // Tabsms tabsms = Tabsms(
//                     //     tabsName: nameController.text,
//                     //     tabsUrl: uRLController.text,
//                     //     favico: "favico");
//                     await myDatabaseTabsms.insertEmp();
//                   // }
//                 },
//                 controller: uRLController,
//                 decoration: const InputDecoration(
//                   hintText: 'Website Url',
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//               const SizedBox(height: 10),
//               // Emp Gender
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Row(
//                     children: [
//                       Text(
//                         'Male',
//                         style: TextStyle(
//                           fontWeight:
//                               isFico ? FontWeight.normal : FontWeight.normal,
//                           color: isFico ? Colors.grey : Colors.blue,
//                         ),
//                       ),
//                       Icon(
//                         Icons.male,
//                         color: isFico ? Colors.grey : Colors.blue,
//                       ),
//                     ],
//                   ),
//                   Switch(
//                       value: isFico,
//                       onChanged: (newValue) {
//                         //
//                         setState(() {
//                           isFico = newValue;
//                         });
//                         //
//                       }),
//                   Row(
//                     children: [
//                       Text(
//                         'Female',
//                         style: TextStyle(
//                           fontWeight:
//                               isFico ? FontWeight.normal : FontWeight.normal,
//                           color: isFico ? Colors.pink : Colors.grey,
//                         ),
//                       ),
//                       Icon(
//                         Icons.male,
//                         color: isFico ? Colors.pink : Colors.grey,
//                       ),
//                     ],
//                   ),
//                 ],
//               ),





              
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [



//                   ElevatedButton(
//                       onPressed: () async {
                       
//                         await myDatabaseTabsms.insertEmp();
//                       },
//                       child: const Text('Add')),

//                 ],
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
