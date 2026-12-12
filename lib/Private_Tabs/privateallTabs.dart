// import 'dart:io';
// import 'dart:math';
// import 'dart:ui';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:get/get.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter/material.dart';
// import 'package:pesums/Private_Tabs/privatemodeloTabs.dart';
// import 'package:pesums/databaseimported.dart';
// import 'package:pesums/main_browser_pesums/main_pb_class/pesumsbrowser.dart';
// import 'package:pesums/main_browser_pesums/main_pb_class/privatepesumsbrowser.dart';
// import 'package:pesums/private/pesumsprivatesearchingX04612.dart';
// import '../AppLangChangFung/applangchangfund.dart';
// import 'package:pesums/settings/settingpagecontroling.dart';
// import 'package:pesums/main_browser_pesums/Scrollbar/miawvsa.dart';

// // ignore_for_file: non_constant_identifier_names

// // ignore_for_file: prefer_contains

// // ignore_for_file: unused_element

// // ignore_for_file: file_names

// // ignore_for_file: unused_local_variable

// // ignore_for_file: avoid_unnecessary_containers

// // ignore_for_file: sized_box_for_whitespace

// // ignore_for_file: prefer_const_literals_to_create_immutables

// // ignore_for_file: deprecated_member_use

// // ignore_for_file: prefer_const_constructors, unnecessary_string_interpolations, use_build_context_synchronously

// class PrivateTabs extends StatefulWidget {
//   const PrivateTabs({super.key});

//   @override
//   State<PrivateTabs> createState() => PrivateTabsState();
// }

// class PrivateTabsState extends State<PrivateTabs> {
//   final dbManager = DatabaseManager();
//   bool isLoading = false;
//   List<PrivateTabsmd> ptmd = List.empty(growable: true);

//   int count = 0;

//   getDataFromPrivateMD() async {
//     //
//     await dbManager.privatetabsdb.initializeDatabase();
//     List<Map<String, Object?>> map = await dbManager.privatetabsdb.getEmpList();
//     for (int i = 0; i < map.length; i++) {
//       //
//       ptmd.add(PrivateTabsmd.toEmp(map[i]));
//       //
//     }
//     count = await dbManager.privatetabsdb.countEmp();
//     setState(() {
//       isLoading = false;
//     });
//     //
//   }

//   LanguageManager get languageManager => Get.find<LanguageManager>();

//   bool push_Replacement = false;

//   final ScrollController _scrollController = ScrollController();

//   @override
//   void initState() {super.initState();
//     getDataFromPrivateMD();
   
//     languageManager.loadLanguage();
    
//   }

//   Future<void> _lFnT() async {
//     languageManager.loadLanguage();
//   }

//   int generateRandomNumber() {
//     Random random = Random();
//     return random.nextInt(1000000); // Generates a number between 0 and 9999999
//   }

//   void _addNewTab() {
//     dbManager.privatetabsdb.insertEmp();
//   }

//   void xsy() {
//     if (ptmd.length == 0) {
//       null;
//     } else {
//       showNotification();
//     }
//   }

//   late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
//       FlutterLocalNotificationsPlugin();

//   void initNotifications() async {
//     var androidInitializationSettings =
//         AndroidInitializationSettings('app_icon');
//     var initializationSettings = InitializationSettings(
//       android: androidInitializationSettings,
//     );
//     await flutterLocalNotificationsPlugin.initialize(
//       initializationSettings,
//       onDidReceiveNotificationResponse: onSelectNotification,
//     );
//   }

//   Future<void> onSelectNotification(
//       NotificationResponse notificationResponse) async {
//     closePRIVATEtabs();
//   }

//   void showNotification() async {
//     var androidPlatformChannelSpecifics = AndroidNotificationDetails(
//       'private_tabs_channel',
//       'Close Private tabs',
//       importance: Importance.low,
//       priority: Priority.low,
//       ongoing: true, // Make the notification sticky
//     );
//     var platformChannelSpecifics = NotificationDetails(
//       android: androidPlatformChannelSpecifics,
//     );
//     await flutterLocalNotificationsPlugin.show(
//       0,
//       'Private tabs',
//       'Close all Private tabs',
//       platformChannelSpecifics,
//     );
//   }

//   Future<void> closePRIVATEtabs() async {
//     await dbManager.privatetabsdb.initializeDatabase();
//     await dbManager.privatetabsdb.deleteAll();

//     icRp();
//   }

//   bool copy = false;
//   @override
//   Widget build(BuildContext context) {
//     SystemChannels.textInput.invokeMethod('TextInput.hide');
//     return WillPopScope(
//       onWillPop: onWillPop,
//       child: Scaffold(
//         resizeToAvoidBottomInset: true,
//         backgroundColor: const Color(0xFF15092A),
//         appBar: AppBar(
//           backgroundColor: const Color.fromARGB(255, 31, 31, 31),
//           foregroundColor: const Color.fromARGB(255, 31, 31, 31),
//           surfaceTintColor: const Color.fromARGB(255, 31, 31, 31),
//           flexibleSpace: ClipRect(
//             child: BackdropFilter(
//               filter: ImageFilter.blur(
//                 sigmaX: 46,
//                 sigmaY: 64,
//               ),
//               child: Container(
//                 color: const Color.fromARGB(184, 31, 21, 49),
//               ),
//             ),
//           ),
//           leading: IconButton(
//               onPressed: () {
//                 if (push_Replacement) {
//                   icRp();
//                   Navigator.push(
//                     context,
//                     PageRouteBuilder(
//                       pageBuilder: (context, _, __) => PrivatePesumsBrowser(
//                         url: '',
//                       ),
//                       transitionDuration: Duration.zero, // cut all animation
//                     ),
//                   );
//                 } else {
//                   Navigator.of(context).pop();
//                 }
//               },
//               icon: SvgPicture.asset(
//                 'img/arrow-back-basic-svgrepo-com.svg',
//                 height: 30,
//                 color: Colors.white,
//               )),
//           title: Container(
//             // width: 77,
//             padding: EdgeInsets.symmetric(horizontal: 6),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(99),
//             ),
//             child: Theme(
//               data: Theme.of(context).copyWith(
//                 splashColor: const Color(0x00000000),
//                 highlightColor: const Color.fromARGB(31, 182, 216, 255),
//               ),
//               child: ListTile(
//                 onTap: () async {
//                   setState(() {
//                     _addNewTab();
//                     Navigator.of(context).pop();
//                     Navigator.push(
//                       context,
//                       PageRouteBuilder(
//                         pageBuilder: (context, _, __) => PrivateSimplerViewOn(),
//                         transitionDuration: Duration.zero, // cut all animation
//                       ),
//                     );
//                   });
//                   getDataFromPrivateMD();
//                   xsy();
//                 },
//                 minLeadingWidth: 0,
//                 // minTileHeight: 0,
//                 title: Text(
//                   languageManager.translations['newprivatetab'] ??
//                       'New Private Tab',
//                   style: TextStyle(
//                       fontWeight: FontWeight.normal,
//                       // overflow: TextOverflow.ellipsis,
//                       color: const Color(0xFFFFFFFF),
//                       fontFamily: 'OCRF',
//                       fontSize: 17,
//                       letterSpacing: -1),
//                 ),
//               ),
//             ),
//           ),
//           centerTitle: false,
//           actions: [
//             Padding(
//                 padding: EdgeInsets.fromLTRB(4, 0, 0, 0),
//                 child: GestureDetector(
//                     onTap: () => {},
//                     child: Container(
//                         child: Transform.translate(
//                             filterQuality: FilterQuality.high,
//                             offset: Offset(-1, -0),
//                             child: Theme(
//                               data: Theme.of(context).copyWith(
//                                 splashColor: const Color(0x00000000),
//                                 highlightColor: const Color(0x02000000),
//                               ),
//                               child: PopupMenuButton(
//                                 onOpened: () {},
//                                 color: Color.fromARGB(255, 255, 255, 255),
//                                 iconSize: 25,
//                                 tooltip: '',
//                                 icon: SvgPicture.asset(
//                                   'img/menu-vertical-svgrepo-com.svg',
//                                   color: Colors.white,
//                                   height: 25,
//                                 ),
//                                 surfaceTintColor: Color(0xFFFFFFFF),
//                                 iconColor: Color.fromARGB(255, 230, 230, 230),
//                                 // initialValue: BouncingScrollPhysics(),
//                                 offset: Offset(66, 60),
//                                 itemBuilder: (context) => [
//                                   PopupMenuItem(
//                                     padding: EdgeInsets.all(0),
//                                     height: 20,
//                                     child: SafeArea(
//                                       child: Container(
//                                         child: SingleChildScrollView(
//                                           physics:
//                                               AlwaysScrollableScrollPhysics(),
//                                           padding: const EdgeInsets.fromLTRB(
//                                               0, 0, 0, 0),
//                                           scrollDirection: Axis.vertical,
//                                           child: Column(children: [
//                                             ListTile(
//                                               contentPadding:
//                                                   EdgeInsets.fromLTRB(
//                                                       22, 0, 22, 0),
//                                               onTap: () {
//                                                 _addNewTab();
//                                                 icRp();
//                                                 Navigator.push(
//                                                   context,
//                                                   PageRouteBuilder(
//                                                     pageBuilder:
//                                                         (context, _, __) =>
//                                                             SimplerViewOn(),
//                                                     transitionDuration:
//                                                         Duration.zero,
//                                                   ),
//                                                 );
//                                               },
//                                               leading: SvgPicture.asset(
//                                                 'img/create-new-page-svgrepo-com.svg',
//                                                 height: 29,
//                                                 color: Color(0xFF343434),
//                                               ),
//                                               title: Text(
//                                                 languageManager
//                                                         .translations['onr'] ??
//                                                     'Open tab',
//                                                 style: TextStyle(
//                                                   // overflow:
//                                                   //     TextOverflow.ellipsis,
//                                                   fontSize: 15,
//                                                   fontFamily: 'OCRF',
//                                                   fontWeight: FontWeight.normal,
//                                                   color: Color(0xFF1B1B1B),
//                                                 ),
//                                               ),
//                                             ),
//                                             ListTile(
//                                               contentPadding:
//                                                   EdgeInsets.fromLTRB(
//                                                       22, 0, 22, 0),
//                                               onTap: () {
//                                                 _addNewTab();
//                                                 icRp();
//                                                 Navigator.push(
//                                                   context,
//                                                   PageRouteBuilder(
//                                                     pageBuilder: (context, _,
//                                                             __) =>
//                                                         PrivateSimplerViewOn(),
//                                                     transitionDuration:
//                                                         Duration.zero,
//                                                   ),
//                                                 );
//                                                 xsy();
//                                               },
//                                               leading: SvgPicture.asset(
//                                                 'img/pesumsprivate.svg',
//                                                 height: 29,
//                                                 color: Color(0xFF343434),
//                                               ),
//                                               title: Text(
//                                                 languageManager.translations[
//                                                         'openprivaatetab'] ??
//                                                     'Open Private tab',
//                                                 style: TextStyle(
//                                                   // overflow:
//                                                   //     TextOverflow.ellipsis,
//                                                   fontSize: 15,
//                                                   fontFamily: 'OCRF',
//                                                   fontWeight: FontWeight.normal,
//                                                   color: Color(0xFF1B1B1B),
//                                                 ),
//                                               ),
//                                             ),
//                                             ListTile(
//                                               contentPadding:
//                                                   EdgeInsets.fromLTRB(
//                                                       22, 0, 22, 0),
//                                               onTap: () {
//                                                 showDialog(
//                                                   context: context,
//                                                   barrierDismissible:
//                                                       true, // Allow dismissing by tapping outside
//                                                   builder:
//                                                       (BuildContext context) {
//                                                     return Container(
//                                                       decoration: BoxDecoration(
//                                                           borderRadius:
//                                                               BorderRadius
//                                                                   .circular(1)),
//                                                       child: AlertDialog(
//                                                         actions: [
//                                                           TextButton(
//                                                             onPressed:
//                                                                 () async {
//                                                               Navigator.of(
//                                                                       context)
//                                                                   .pop();
//                                                             },
//                                                             child: Text(
//                                                               languageManager
//                                                                           .translations[
//                                                                       'cancle'] ??
//                                                                   'Cancle',
//                                                               style: TextStyle(
//                                                                 fontSize: 18,
//                                                                 fontFamily:
//                                                                     'OCRF',
//                                                                 fontWeight:
//                                                                     FontWeight
//                                                                         .normal,
//                                                                 color:
//                                                                     Colors.blue,
//                                                               ),
//                                                             ),
//                                                           ),
//                                                           TextButton(
//                                                             onPressed:
//                                                                 () async {
//                                                               await dbManager
//                                                                   .privatetabsdb
//                                                                   .initializeDatabase();
//                                                               await dbManager
//                                                                   .privatetabsdb
//                                                                   .deleteAll();

//                                                               icRp();
//                                                               Navigator.push(
//                                                                 context,
//                                                                 PageRouteBuilder(
//                                                                   pageBuilder: (context,
//                                                                           animation1,
//                                                                           secondaryAnimation) =>
//                                                                       Miawvsa(),
//                                                                   transitionDuration:
//                                                                       Duration
//                                                                           .zero,
//                                                                 ),
//                                                               );
//                                                               push_Replacement =
//                                                                   true;
//                                                               Navigator.push(
//                                                                 context,
//                                                                 PageRouteBuilder(
//                                                                   pageBuilder: (context,
//                                                                           _,
//                                                                           __) =>
//                                                                       PrivateTabsView(),
//                                                                   transitionDuration:
//                                                                       Duration
//                                                                           .zero, // cut all animation
//                                                                 ),
//                                                               );
//                                                             },
//                                                             child: Text(
//                                                               languageManager
//                                                                           .translations[
//                                                                       'closealltabsdone'] ??
//                                                                   'Close all tabs',
//                                                               style:
//                                                                   const TextStyle(
//                                                                 overflow:
//                                                                     TextOverflow
//                                                                         .ellipsis,
//                                                                 fontSize: 18,
//                                                                 fontFamily:
//                                                                     'OCRF',
//                                                                 fontWeight:
//                                                                     FontWeight
//                                                                         .normal,
//                                                                 color:
//                                                                     Colors.red,
//                                                               ),
//                                                             ),
//                                                           ),
//                                                         ],
//                                                         title: Text(
//                                                           languageManager
//                                                                       .translations[
//                                                                   'closealltabs'] ??
//                                                               'Close all tabs?',
//                                                           style: TextStyle(
//                                                             overflow:
//                                                                 TextOverflow
//                                                                     .ellipsis,
//                                                             fontSize: 18,
//                                                             fontFamily: 'OCRF',
//                                                             fontWeight:
//                                                                 FontWeight
//                                                                     .normal,
//                                                             color: Color(
//                                                                 0xFF1B1B1B),
//                                                           ),
//                                                         ),
//                                                         content: Text(
//                                                           languageManager
//                                                                       .translations[
//                                                                   'closeallprivatetabs'] ??
//                                                               'All of your closing tabs cannot be reopened.',
//                                                           style: TextStyle(
//                                                             fontSize: 14,
//                                                             fontFamily: 'OCRF',
//                                                             fontWeight:
//                                                                 FontWeight
//                                                                     .normal,
//                                                             color: Color(
//                                                                 0xFF1B1B1B),
//                                                           ),
//                                                         ),
//                                                       ),
//                                                     );
//                                                   },
//                                                 );
//                                               },
//                                               leading: SvgPicture.asset(
//                                                 'img/3.svg',
//                                                 height: 22,
//                                                 color: Color(0xFF343434),
//                                               ),
//                                               title: Text(
//                                                 languageManager.translations[
//                                                         'closealltabsdone'] ??
//                                                     'Close all tabs',
//                                                 style: TextStyle(
//                                                   fontSize: 15,
//                                                   fontFamily: 'OCRF',
//                                                   fontWeight: FontWeight.normal,
//                                                   color: Color(0xFF1B1B1B),
//                                                 ),
//                                               ),
//                                             ),
//                                             ListTile(
//                                               contentPadding:
//                                                   EdgeInsets.fromLTRB(
//                                                       22, 0, 22, 0),
//                                               onTap: () {
//                                                 if (ptmd.isEmpty) {
//                                                   _addNewTab();
//                                                 }
//                                                 Navigator.of(context).pop();

//                                                 Navigator.push(
//                                                   context,
//                                                   PageRouteBuilder(
//                                                     pageBuilder:
//                                                         (context, _, __) =>
//                                                             SetPagCont(),
//                                                     transitionDuration: Duration
//                                                         .zero, // cut all animation
//                                                   ),
//                                                 );
//                                               },
//                                               leading: SvgPicture.asset(
//                                                 'img/settings-svgrepo-com (2).svg',
//                                                 height: 29,
//                                                 color: Color(0xFF343434),
//                                               ),
//                                               title: Text(
//                                                 languageManager.translations[
//                                                         'settings'] ??
//                                                     '',
//                                                 style: TextStyle(
//                                                   overflow:
//                                                       TextOverflow.ellipsis,
//                                                   fontSize: 15,
//                                                   fontFamily: 'OCRF',
//                                                   fontWeight: FontWeight.normal,
//                                                   color: Color(0xFF1B1B1B),
//                                                 ),
//                                               ),
//                                             ),
//                                             ListTile(
//                                               contentPadding:
//                                                   EdgeInsets.fromLTRB(
//                                                       22, 0, 22, 0),
//                                               onTap: () {
//                                                 _addNewTab();
//                                                 Navigator.of(context).pop();
//                                                 Navigator.pushReplacement(
//                                                   context,
//                                                   PageRouteBuilder(
//                                                     pageBuilder: (context, _,
//                                                             __) =>
//                                                         PrivatePesumsBrowser(
//                                                       url: '',
//                                                     ),
//                                                     transitionDuration: Duration
//                                                         .zero, // cut all animation
//                                                   ),
//                                                 );
//                                               },
//                                               leading: SvgPicture.asset(
//                                                 'img/arrow-back-basic-svgrepo-com.svg',
//                                                 height: 29,
//                                                 color: Color(0xFF343434),
//                                               ),
//                                               title: Text(
//                                                 languageManager
//                                                         .translations['exit'] ??
//                                                     '',
//                                                 style: TextStyle(
//                                                   overflow:
//                                                       TextOverflow.ellipsis,
//                                                   fontSize: 15,
//                                                   fontFamily: 'OCRF',
//                                                   fontWeight: FontWeight.normal,
//                                                   color: Color(0xFF1B1B1B),
//                                                 ),
//                                               ),
//                                             ),
//                                           ]),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ))))),
//           ],
//         ),
//         // delete-svgrepo-com
//         body: isLoading
//             ? Center(
//                 child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Center(
//                     child: SvgPicture.asset(
//                         'img/website-page-web-svgrepo-com.svg',
//                         height: 69,
//                         color: const Color.fromARGB(255, 255, 10, 10)),
//                   ),
//                   SizedBox(
//                     height: 22,
//                   ),
//                   Text(
//                     languageManager.translations['ullfpth'] ??
//                         "You'll find Pesums tabs here",
//                     style: TextStyle(
//                         overflow: TextOverflow.ellipsis,
//                         fontSize: 14,
//                         fontFamily: 'OCRF',
//                         fontWeight: FontWeight.normal,
//                         color: Colors.grey),
//                   ),
//                   Container(
//                     padding: EdgeInsets.symmetric(horizontal: 22),
//                     child: Text(
//                       textAlign: TextAlign.center,
//                       languageManager.translations['otvdpst'] ??
//                           "Open Tabs to visit different pages at same time",
//                       style: TextStyle(
//                           overflow: TextOverflow.fade,
//                           fontSize: 11,
//                           fontFamily: 'OCRF',
//                           fontWeight: FontWeight.normal,
//                           color: const Color(0xFFB6B6B6)),
//                     ),
//                   ),
//                 ],
//               )

//                 //  CircularProgressIndicator(),
//                 )
//             : ptmd.isEmpty
//                 ? Center(
//                     child: Container(
//                     color: const Color(0xFFF0F6F8),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Center(
//                           child: SvgPicture.asset(
//                             'img/secureweb.svg',
//                             height: 69,
//                           ),
//                         ),
//                         SizedBox(
//                           height: 22,
//                         ),
//                         Text(
//                           languageManager.translations['ullfpth'] ??
//                               "You'll find Pesums tabs here",
//                           style: TextStyle(
//                               overflow: TextOverflow.ellipsis,
//                               fontSize: 14,
//                               fontFamily: 'OCRF',
//                               fontWeight: FontWeight.normal,
//                               color: const Color.fromARGB(255, 49, 49, 49)),
//                         ),
//                         Container(
//                           padding: EdgeInsets.symmetric(horizontal: 22),
//                           child: Text(
//                             textAlign: TextAlign.center,
//                             languageManager.translations['otvdpst'] ??
//                                 "Open Tabs to visit different pages at same time",
//                             style: TextStyle(
//                                 overflow: TextOverflow.fade,
//                                 fontSize: 11,
//                                 fontFamily: 'OCRF',
//                                 fontWeight: FontWeight.normal,
//                                 color: Color.fromARGB(255, 69, 69, 69)),
//                           ),
//                         ),
//                       ],
//                     ),
//                   )

//                     //  CircularProgressIndicator(),
//                     )
//                 : Center(
//                     child: RefreshIndicator(
//                       onRefresh: _lFnT,
//                       displacement: 40,
//                       edgeOffset: 4,
//                       strokeWidth: 1.8,
//                       backgroundColor: Color.fromARGB(255, 231, 241, 246),
//                       color: const Color.fromARGB(255, 52, 52, 52),
//                       child: Container(
//                         child: GridView.builder(
//                           // reverse: true,
//                           // controller: _scrollController,
//                           physics: AlwaysScrollableScrollPhysics(),
//                           gridDelegate:
//                               SliverGridDelegateWithFixedCrossAxisCount(
//                                   childAspectRatio: 0.8, crossAxisCount: 2),
//                           itemCount: ptmd.length,
//                           itemBuilder: (context, index) {
//                             ptmd.sort((a, b) => b.id!.compareTo(a.id as num));
//                             var revhis = ptmd.toList();

//                             var bingico = false;

//                             String replaceUrlPrefix(String url) {
//                               // Remove prefix
//                               if (url.startsWith('https://www.')) {
//                                 url = url.replaceFirst('https://www.', '');
//                               } else if (url.startsWith('http://')) {
//                                 url = url.replaceFirst('http://', '');
//                               } else {
//                                 url = url.replaceFirst('https://', '');
//                               }
//                               // Remove trailing digits
//                               url = url.replaceAll(RegExp(r'\d+$'), '');
//                               // Remove trailing slash
//                               url = url.replaceAll(RegExp(r'\/$'), '');
//                               return url;
//                             }

//                             String fullUrlPrefix(String url) {
//                               // Remove prefix
//                               if (url.startsWith('https://')) {
//                                 url = url.replaceAll(RegExp(r'\d+$'), '');
//                                 // Remove trailing slash
//                                 url = url.replaceAll(RegExp(r'\/$'), '');
//                               }
//                               return url;
//                             }

//                             if (revhis[index].favico == 'll') {
//                               bingico = true;
//                             }

//                             return Transform.translate(
//                               filterQuality: FilterQuality.high,
//                               offset: Offset(0, 0.46),
//                               child: GestureDetector(
//                                 onLongPress: () {
//                                   Clipboard.setData(ClipboardData(
//                                       text: '${fullUrlPrefix(
//                                     revhis[index].tabsUrl,
//                                   )}'));
//                                   _buildDte();
//                                 },
//                                 onTap: () async {
//                                   privateurlfromtab = revhis[index].tabsUrl;

//                                   privateurlfromtab = revhis[index].tabsUrl;
//                                   if (RegExp(r'\d+$')
//                                       .hasMatch(privateurlfromtab)) {
//                                     privateurlfromtab = "";
//                                   }
//                                   privateload_Tab = true;

//                                   Navigator.of(context).pop();
//                                   Navigator.pushReplacement(
//                                     context,
//                                     PageRouteBuilder(
//                                       pageBuilder: (context, _, __) =>
//                                           PrivatePesumsBrowser(
//                                         url: '',
//                                       ),
//                                       transitionDuration:
//                                           Duration.zero, // cut all animation
//                                     ),
//                                   );
//                                 },
//                                 child: Center(
//                                   child: Container(
//                                     padding: EdgeInsets.fromLTRB(9, 10, 9, 10),
//                                     color: Color(0x00FFFFFF),
//                                     child: Stack(
//                                       children: [
//                                         Transform.translate(
//                                           filterQuality: FilterQuality.high,
//                                           offset: Offset(0, 0),
//                                           child: Center(
//                                             child: Container(
//                                               height: 220,
//                                               width: 180,
//                                               padding: EdgeInsets.all(6),
//                                               decoration: BoxDecoration(
//                                                 color: const Color.fromARGB(255, 40, 12, 83),
//                                                 border: Border.all(
//                                                     color: const Color.fromARGB(
//                                                         93, 140, 8, 255),
//                                                     width: 0.6),
//                                                 boxShadow: [
//                                                   BoxShadow(
//                                                     color: const Color.fromARGB(
//                                                         93, 140, 8, 255),
//                                                     offset: Offset(0, 0),
//                                                     blurRadius: 2,
//                                                   ),
//                                                 ],
//                                                 borderRadius: BorderRadius.all(
//                                                     Radius.circular(12)),
//                                               ),
//                                               child: Column(
//                                                 crossAxisAlignment:
//                                                     CrossAxisAlignment.start,
//                                                 children: [
//                                                   Container(
//                                                     color: const Color.fromARGB(255, 40, 12, 83),
//                                                     child: Row(
//                                                       children: [
//                                                         CircleAvatar(
//                                                           radius: 12,
//                                                           backgroundColor:
//                                                               Color.fromARGB(255, 40, 12, 83),
//                                                           child: Padding(
//                                                             padding:
//                                                                 EdgeInsets.all(
//                                                                     0),
//                                                             child: Container(
//                                                               width: 27,
//                                                               height: 27,
//                                                               decoration:
//                                                                   BoxDecoration(
//                                                                 color: revhis[index]
//                                                                             .tabsUrl
//                                                                             .contains(
//                                                                                 'whatsapp') ||
//                                                                         revhis[index]
//                                                                             .tabsUrl
//                                                                             .contains(
//                                                                                 'youtube')
//                                                                     ? const Color
//                                                                         .fromARGB(
//                                                                         0,
//                                                                         255,
//                                                                         255,
//                                                                         255)
//                                                                     : Colors
//                                                                         .white,
// // white color
//                                                                 borderRadius: revhis[index]
//                                                                             .tabsUrl
//                                                                             .contains(
//                                                                                 'whatsapp') ||
//                                                                         revhis[index]
//                                                                             .tabsUrl
//                                                                             .contains(
//                                                                                 'youtube')
//                                                                     ? BorderRadius
//                                                                         .circular(
//                                                                             0)
//                                                                     : BorderRadius
//                                                                         .circular(
//                                                                             99),
//                                                                 image:
//                                                                     DecorationImage(
//                                                                   image: bingico
//                                                                       ? AssetImage(
//                                                                           'img/aico.png')
//                                                                       : revhis[index].favico.contains(revhis[index]
//                                                                               .tabsUrl)
//                                                                           ? FileImage(File(revhis[index]
//                                                                               .favico))
//                                                                           : FileImage(
//                                                                               File(revhis[index].favico)),
//                                                                   fit: BoxFit
//                                                                       .contain,
//                                                                 ),
//                                                               ),
//                                                             ),
//                                                           ),
//                                                         ),
//                                                         SizedBox(width: 5),
//                                                         Expanded(
//                                                             child: Text(
//                                                           replaceUrlPrefix(
//                                                             revhis[index]
//                                                                 .tabsUrl,
//                                                           ),
//                                                           style: TextStyle(
//                                                             fontSize: 12,
//                                                             color: const Color
//                                                                 .fromARGB(255,
//                                                                 255, 255, 255),
//                                                             fontFamily: 'OCRF',
//                                                             letterSpacing: -1,
//                                                             overflow:
//                                                                 TextOverflow
//                                                                     .ellipsis,
//                                                           ),
//                                                         )),
//                                                         SizedBox(width: 5),
//                                                         GestureDetector(
//                                                           onTap: () async {
//                                                             push_Replacement =
//                                                                 true;
//                                                             await dbManager
//                                                                 .privatetabsdb
//                                                                 .deleteEmp(ptmd[
//                                                                     index]);

//                                                             List<PrivateTabsmd>
//                                                                 updatedptmd =
//                                                                 ptmd
//                                                                     .where((tab) =>
//                                                                         tab.id !=
//                                                                         ptmd[index]
//                                                                             .id)
//                                                                     .toList();
//                                                             if (mounted) {
//                                                               setState(() {
//                                                                 ptmd =
//                                                                     updatedptmd;
//                                                               });
//                                                             }
//                                                           },
//                                                           child: Row(
//                                                             mainAxisAlignment:
//                                                                 MainAxisAlignment
//                                                                     .end,
//                                                             children: [
//                                                               CircleAvatar(
//                                                                 radius: 10,
//                                                                 backgroundColor:
//                                                                     Color(
//                                                                         0x00005EFF),
//                                                                 child:
//                                                                     SvgPicture
//                                                                         .asset(
//                                                                   'img/3.svg',
//                                                                   color: const Color
//                                                                       .fromARGB(
//                                                                       255,
//                                                                       255,
//                                                                       255,
//                                                                       255),
//                                                                   height: 22,
//                                                                 ),
//                                                               ),
//                                                             ],
//                                                           ),
//                                                         ),
//                                                       ],
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.fromLTRB(
//                                               1, 36, 1, 1),
//                                           child: Container(
//                                             decoration: BoxDecoration(
//                                               color: const Color.fromARGB(255, 40, 12, 83),

// // white color
//                                               borderRadius: BorderRadius.only(
//                                                 bottomLeft: Radius.circular(12),
//                                                 bottomRight:
//                                                     Radius.circular(12),
//                                               ),
//                                               image: DecorationImage(
//                                                 image: FileImage(File(
//                                                     revhis[index]
//                                                         .tabsLoadedpage)),
//                                                 fit: BoxFit.fitHeight,
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                         Center(
//                                           child: Container(
//                                             padding: EdgeInsets.fromLTRB(
//                                                 12, 12, 12, 0),
//                                             child: Text(
//                                               revhis[index]
//                                                       .tabsName
//                                                       .startsWith('New Tab')
//                                                   ? revhis[index]
//                                                       .tabsName
//                                                       .replaceAll(
//                                                           RegExp(
//                                                               r'New Tab\s*:\d*$'),
//                                                           'New Tab')
//                                                       .replaceAll(
//                                                           '- Google Search', '')
//                                                   : '',
//                                               style: TextStyle(
//                                                 fontSize: 14.6,
//                                                 color: const Color.fromARGB(
//                                                     255, 255, 255, 255),
//                                                 fontFamily: 'OCRF',
//                                                 overflow: TextOverflow.ellipsis,
//                                               ),
//                                             ),
//                                           ),
//                                         )
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//                     ),
//                   ),
//       ),
//     );
//   }

//   void icRp() {
//     while (Navigator.canPop(context)) {
//       Navigator.of(context).pop();
//     }
//   }

//   Future<bool> onWillPop() async {
//     if (ptmd.isEmpty) {
//       Navigator.of(context).pop();
//       _addNewTab();
//       Navigator.pushReplacement(
//         context,
//         PageRouteBuilder(
//           pageBuilder: (context, _, __) => PrivatePesumsBrowser(
//             url: '',
//           ),
//           transitionDuration: Duration.zero, // cut all animation
//         ),
//       );
//     }
//     if (push_Replacement) {
//       icRp();
//       Navigator.push(
//         context,
//         PageRouteBuilder(
//           pageBuilder: (context, _, __) => Miawvsa(),
//           transitionDuration: Duration.zero,
//         ),
//       );
//     } else {
//       Navigator.of(context).pop();
//     }
//     return Future.value(true);
//   }

//   _buildDte() {
//     return ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//       padding: EdgeInsets.fromLTRB(0, 0, 0, 60),
//       duration: Duration(seconds: 2),
//       content: Container(
//         padding: EdgeInsets.all(2),
//         decoration: BoxDecoration(
//             color: Color.fromARGB(255, 222, 222, 222),
//             borderRadius: BorderRadius.circular(33)),
//         alignment: Alignment.center,
//         child: Text(
//           languageManager.translations['copied'] ?? 'Copied',
//           style: TextStyle(
//               overflow: TextOverflow.ellipsis,
//               color: Color(0xFF131313),
//               fontFamily: 'OCRF',
//               fontSize: 13),
//         ),
//       ),
//       width: 68,
//       behavior: SnackBarBehavior.floating,
//       backgroundColor: Color(0x00FFFFFF),
//       elevation: 0,
//     ));
//   }
// }

// class PrivateTabsView extends StatelessWidget {
//   const PrivateTabsView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       backgroundColor: const Color.fromARGB(0, 53, 18, 85),
//       appBar: AppBar(
//         toolbarHeight: 1,
//         shadowColor: Colors.transparent,
//         backgroundColor: const Color.fromARGB(255, 53, 18, 85),
//         foregroundColor: Color.fromARGB(255, 53, 18, 85),
//         surfaceTintColor: Color.fromARGB(255, 53, 18, 85),
//         bottomOpacity: 0,
//         toolbarOpacity: 0,
//       ),
//       body: PrivateTabs(),
//     );
//   }
// }
