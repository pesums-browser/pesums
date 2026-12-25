// ignore_for_file: deprecated_member_use

import 'package:pesums/pesums_color.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pesums/downloadfile/downloadingdatabase.dart';
import 'package:pesums/downloadfile/downloadingmodel.dart';
import 'package:pesums/settings/settingpagecontroling.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';

// ignore_for_file: prefer_const_constructors, unnecessary_string_interpolations, use_build_context_synchronously

class Dloadingfiles extends StatefulWidget {
  const Dloadingfiles({super.key});

  @override
  State<Dloadingfiles> createState() => _DloadingfilesState();
}

class _DloadingfilesState extends State<Dloadingfiles> {
  void icRp() {
    while (Navigator.canPop(context)) {
      Navigator.of(context).pop();
    }
  }

  bool isLoading = false;
  List<DownloadingFileModel> dfm = List.empty(growable: true);
  final DownloadingDatabase dfdb = DownloadingDatabase();
  int count = 0;

  getDataFromDb() async {
    //
    await dfdb.initializeDatabase();
    List<Map<String, Object?>> map = await dfdb.getEmpList();
    for (int i = 0; i < map.length; i++) {
      //
      dfm.add(DownloadingFileModel.toEmp(map[i]));
      //
    }
    count = await dfdb.countEmp();
    setState(() {
      isLoading = false;
    });
    //
  }

  LanguageManager get languageManager => Get.find<LanguageManager>();
  // final PesumsDownloader pesumsDownloader = Get.put(PesumsDownloader());
  @override
  void initState() {
    getDataFromDb();
    languageManager.loadLanguage();
    super.initState();
  }

  bool copy = false;
  @override
  Widget build(BuildContext context) {
    SystemChannels.textInput.invokeMethod('TextInput.hide');

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFFFFFFF).pt,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 139, 172, 255),
        shadowColor: Colors.transparent,
        foregroundColor: Colors.white.pt,
        surfaceTintColor: Colors.white.pt,
        leading: IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: SvgPicture.asset(
              'img/arrow-back-basic-svgrepo-com.svg',
              height: 30,
              // ignore: deprecated_member_use
              color: Color(0xFFFFFFFF).pt,
            )),
        title: Text(
          languageManager.translations['dfm'] ?? 'dfm',
          style: TextStyle(
            fontWeight: FontWeight.normal,
            color: Color(0xFFFFFFFF).pt,
            fontFamily: 'OCRF',
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
              padding: EdgeInsets.fromLTRB(4, 0, 0, 0),
              child: GestureDetector(
                  onTap: () => {},
                  child: Container(
                      child: Transform.translate(
                          filterQuality: FilterQuality.high,
                          offset: Offset(-1, -0),
                          child: Theme(
                            data: Theme.of(context).copyWith(
                              splashColor: const Color(0x00000000).pt,
                              highlightColor: const Color(0x02000000).pt,
                            ),
                            child: PopupMenuButton(
                              onOpened: () {},
                              tooltip: '',
                              color: Color.fromARGB(255, 255, 255, 255).pt,
                              iconSize: 25,
                              icon: SvgPicture.asset(
                                'img/settings-svgrepo-com (2).svg',
                                color: Color(0xFFFFFFFF).pt,
                                height: 25,
                              ),
                              surfaceTintColor: Color(0xFFFFFFFF).pt,
                              iconColor: Color.fromARGB(255, 230, 230, 230).pt,
                              // initialValue: BouncingScrollPhysics(),
                              offset: Offset(66, 60),
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  padding: EdgeInsets.all(0),
                                  height: 20,
                                  child: SafeArea(
                                    child: SizedBox(
                                      child: SingleChildScrollView(
                                        physics:
                                            AlwaysScrollableScrollPhysics(),
                                        padding: const EdgeInsets.fromLTRB(
                                            0, 0, 0, 0),
                                        scrollDirection: Axis.vertical,
                                        child: Column(children: [
                                          ListTile(
                                            contentPadding: EdgeInsets.fromLTRB(
                                                22, 0, 22, 0),
                                            onTap: () {
                                              deleteAllData();
                                            },
                                            leading: SvgPicture.asset(
                                              'img/delete-svgrepo-com.svg',
                                              height: 27,
                                              color: Color(0xFF232323).pt,
                                            ),
                                            title: Text(
                                              languageManager.translations[
                                                      'deleteall'] ??
                                                  'Delete all',
                                              style: TextStyle(
                                                overflow: TextOverflow.ellipsis,
                                                fontSize: 15,
                                                fontFamily: 'OCRF',
                                                fontWeight: FontWeight.normal,
                                                color: Color(0xFF1B1B1B).pt,
                                              ),
                                            ),
                                          ),
                                          // ListTile(
                                          //   contentPadding: EdgeInsets.fromLTRB(
                                          //       22, 0, 22, 0),
                                          //   onTap: () {
                                          //     Navigator.push(
                                          //       context,
                                          //       PageRouteBuilder(
                                          //         pageBuilder: (context,
                                          //                 animation1,
                                          //                 secondaryAnimation) =>
                                          //             SetPagCont(),
                                          //         transitionDuration: Duration
                                          //             .zero, // cut all animation
                                          //       ),
                                          //     );
                                          //   },
                                          //   leading: SvgPicture.asset(
                                          //     'img/settings-svgrepo-com (2).svg',
                                          //     height: 29,
                                          //     color: Color(0xFF343434),
                                          //   ),
                                          //   title: Text(
                                          //     languageManager.translations[
                                          //             'settings'] ??
                                          //         '',
                                          //     style: TextStyle(
                                          //       overflow: TextOverflow.ellipsis,
                                          //       fontSize: 15,
                                          //       fontFamily: 'OCRF',
                                          //       fontWeight: FontWeight.normal,
                                          //       color: Color(0xFF1B1B1B),
                                          //     ),
                                          //   ),
                                          // ),
                                          ListTile(
                                            contentPadding: EdgeInsets.fromLTRB(
                                                22, 0, 22, 0),
                                            onTap: () {
                                              Navigator.of(context).pop();
                                              Navigator.of(context).pop();
                                            },
                                            leading: SvgPicture.asset(
                                              'img/arrow-back-basic-svgrepo-com.svg',
                                              height: 29,
                                              color: Color(0xFF343434).pt,
                                            ),
                                            title: Text(
                                              languageManager
                                                      .translations['exit'] ??
                                                  '',
                                              style: TextStyle(
                                                overflow: TextOverflow.ellipsis,
                                                fontSize: 15,
                                                fontFamily: 'OCRF',
                                                fontWeight: FontWeight.normal,
                                                color: Color(0xFF1B1B1B).pt,
                                              ),
                                            ),
                                          ),
                                        ]),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ))))),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : dfm.isEmpty
              ? Center(
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Center(
                      child: SvgPicture.asset('img/b1.svg',
                          height: 69,
                          color: const Color.fromARGB(255, 75, 75, 75).pt),
                    ),
                    SizedBox(
                      height: 22,
                    ),
                    Text(
                      "You'll find your dfm here",
                      style: TextStyle(
                          overflow: TextOverflow.ellipsis,
                          fontSize: 14,
                          fontFamily: 'OCRF',
                          fontWeight: FontWeight.normal,
                          color: Colors.grey.pt),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 22),
                      child: Text(
                        textAlign: TextAlign.center,
                        "You can bookmark sites to visit anytime",
                        style: TextStyle(
                            overflow: TextOverflow.fade,
                            fontSize: 11,
                            fontFamily: 'OCRF',
                            fontWeight: FontWeight.normal,
                            color: const Color(0xFFB6B6B6).pt),
                      ),
                    ),
                  ],
                ))
              : Padding(
                  padding: const EdgeInsets.fromLTRB(0, 2, 0, 0),
                  child: ListView.builder(
                      physics: AlwaysScrollableScrollPhysics(),
                      // reverse: true,
                      itemCount: dfm.length,
                      // ignore: body_might_complete_normally_nullable
                      itemBuilder: (context, index) {
                        dfm.sort((a, b) => b.id!.compareTo(a.id as num));
                        var revhis = dfm.toList();

                        return Container(
                          padding: EdgeInsets.all(0),
                          color: Color(0xFFFFFFFF).pt,
                          child: Column(
                            children: [
                              ListTile(
                                  leading: GestureDetector(
                                    child: CircleAvatar(
                                      radius: 12,
                                      backgroundColor: Colors.white.pt,
                                      child: Padding(
                                        padding: EdgeInsets.all(0),
                                        child: Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: const Color.fromARGB(255,
                                                255, 255, 255).pt, // white color
                                            borderRadius:
                                                BorderRadius.circular(99),
                                            //     BorderRadius.circular(99),
                                            image: DecorationImage(
                                              image: AssetImage('img/aico.png'),
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    revhis[index].fileName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.normal,
                                      fontSize: 13,
                                      fontFamily: 'OCRF',
                                      color: const Color(0xFF0C0C0C).pt,
                                    ),
                                  ),
                                  subtitle: Text(
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    '${revhis[index].fileSize}',
                                    style: TextStyle(
                                        fontWeight: FontWeight.normal,
                                        fontSize: 11,
                                        fontFamily: 'OCRF',
                                        color: const Color(0xFF0C0C0C).pt,
                                        letterSpacing: -0.6),
                                  ),
                                  trailing: Transform.translate(
                                      filterQuality: FilterQuality.high,
                                      offset: Offset(11, 0),
                                      child: Theme(
                                        data: Theme.of(context).copyWith(
                                          splashColor: const Color(0x00000000).pt,
                                          highlightColor:
                                              const Color.fromARGB(4, 0, 0, 0).pt,
                                        ),
                                        child: PopupMenuButton(
                                          onOpened: () {},
                                          tooltip: '',
                                          color: Color(0xFFFFFFFF).pt,
                                          iconSize: 25,
                                          icon: SvgPicture.asset(
                                            'img/menu-vertical-svgrepo-com.svg',
                                            color: Color.fromARGB(
                                                255, 136, 174, 209),
                                            height: 25,
                                          ),
                                          surfaceTintColor: Color(0x00FFFFFF).pt,
                                          iconColor: Color(0xFF000000).pt,
                                          // initialValue: BouncingScrollPhysics(),
                                          offset: Offset(66, 60),
                                          itemBuilder: (context) => [
                                            PopupMenuItem(
                                              padding: EdgeInsets.all(0),
                                              height: 20,
                                              child: SafeArea(
                                                child: SizedBox(
                                                  child: SingleChildScrollView(
                                                    physics:
                                                        AlwaysScrollableScrollPhysics(),
                                                    padding: const EdgeInsets
                                                        .fromLTRB(0, 0, 0, 0),
                                                    scrollDirection:
                                                        Axis.vertical,
                                                    child: Column(children: [
                                                      ListTile(
                                                        contentPadding:
                                                            EdgeInsets.fromLTRB(
                                                                22, 0, 22, 0),
                                                        onTap: () async {
                                                          await dfdb.deleteEmp(
                                                              dfm[index]);
                                                          List<DownloadingDatabase>
                                                              updateddfm = dfm
                                                                  .where((employee) =>
                                                                      employee
                                                                          .id !=
                                                                      dfm[index]
                                                                          .id)
                                                                  .cast<
                                                                      DownloadingDatabase>()
                                                                  .toList();
                                                          if (mounted) {
                                                            setState(() {
                                                              dfm = updateddfm.cast<
                                                                  DownloadingFileModel>();
                                                            });
                                                          }
                                                          Navigator.of(context)
                                                              .pop();
                                                        },
                                                        leading:
                                                            SvgPicture.asset(
                                                          'img/delete-svgrepo-com.svg',
                                                          height: 27,
                                                          color:
                                                              Color(0xFF232323),
                                                        ),
                                                        title: Text(
                                                          languageManager
                                                                      .translations[
                                                                  'delete'] ??
                                                              'Delete',
                                                          style: TextStyle(
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            fontSize: 15,
                                                            fontFamily: 'OCRF',
                                                            fontWeight:
                                                                FontWeight
                                                                    .normal,
                                                            color: Color(
                                                                0xFF1B1B1B),
                                                          ),
                                                        ),
                                                      ),
                                                      ListTile(
                                                        contentPadding:
                                                            EdgeInsets.fromLTRB(
                                                                22, 0, 22, 0),
                                                        onTap: () {},
                                                        leading:
                                                            SvgPicture.asset(
                                                          'img/edit-svgrepo-com.svg',
                                                          height: 29,
                                                          color:
                                                              Color(0xFF343434),
                                                        ),
                                                        title: Text(
                                                          languageManager
                                                                      .translations[
                                                                  'edit'] ??
                                                              'Edit',
                                                          style: TextStyle(
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            fontSize: 15,
                                                            fontFamily: 'OCRF',
                                                            fontWeight:
                                                                FontWeight
                                                                    .normal,
                                                            color: Color(
                                                                0xFF1B1B1B),
                                                          ),
                                                        ),
                                                      ),
                                                      ListTile(
                                                        contentPadding:
                                                            EdgeInsets.fromLTRB(
                                                                22, 0, 22, 0),
                                                        onTap: () {
                                                          Navigator.of(context)
                                                              .pop();

                                                          // Navigator
                                                          //     .pushReplacement(
                                                          //   context,
                                                          //   PageRouteBuilder(
                                                          //     pageBuilder: (context,
                                                          //             _, __) =>
                                                          //         PesumsBrowser(url: '',),
                                                          //     transitionDuration:
                                                          //         Duration
                                                          //             .zero, // cut all animation
                                                          //   ),
                                                          // );
                                                        },
                                                        leading:
                                                            SvgPicture.asset(
                                                          'img/website-click-svgrepo-com.svg',
                                                          height: 29,
                                                          color:
                                                              Color(0xFF343434),
                                                        ),
                                                        title: Text(
                                                          languageManager
                                                                      .translations[
                                                                  'visit'] ??
                                                              'Visit',
                                                          style: TextStyle(
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            fontSize: 15,
                                                            fontFamily: 'OCRF',
                                                            fontWeight:
                                                                FontWeight
                                                                    .normal,
                                                            color: Color(
                                                                0xFF1B1B1B),
                                                          ),
                                                        ),
                                                      ),
                                                      ListTile(
                                                        contentPadding:
                                                            EdgeInsets.fromLTRB(
                                                                22, 0, 22, 0),
                                                        onTap: () {
                                                          Navigator.of(context)
                                                              .pop();
                                                          Navigator.of(context)
                                                              .pop();
                                                        },
                                                        leading:
                                                            SvgPicture.asset(
                                                          'img/arrow-back-basic-svgrepo-com.svg',
                                                          height: 29,
                                                          color:
                                                              Color(0xFF343434),
                                                        ),
                                                        title: Text(
                                                          languageManager
                                                                      .translations[
                                                                  'exit'] ??
                                                              'Exit',
                                                          style: TextStyle(
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            fontSize: 15,
                                                            fontFamily: 'OCRF',
                                                            fontWeight:
                                                                FontWeight
                                                                    .normal,
                                                            color: Color(
                                                                0xFF1B1B1B),
                                                          ),
                                                        ),
                                                      ),
                                                    ]),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ))),
                            ],
                          ),
                        );
                      }),
                ),
    );
  }

  Future<void> deleteAllData() async {
    return await showDialog(
      context: context,
      barrierDismissible: true, // Allow dismissing by tapping outside
      builder: (BuildContext context) {
        return AlertDialog(
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
              },
              child: Text(
                languageManager.translations['cancle'] ?? 'Cancle',
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: 'OCRF',
                  fontWeight: FontWeight.normal,
                  color: Colors.black.pt,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                await dfdb.initializeDatabase();
                await dfdb.deleteAll();

                Future.delayed(Duration(microseconds: 600), () {
                  setState(() {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                    Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        pageBuilder:
                            (context, animation1, secondaryAnimation) =>
                                DownloadingFilesView(),
                        transitionDuration: Duration.zero, // cut all animation
                      ),
                    );
                  });
                });
              },
              child: Text(
                languageManager.translations['deleteall'] ?? 'Delete all',
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: 'OCRF',
                  fontWeight: FontWeight.normal,
                  color: Colors.red,
                ),
              ),
            ),
          ],
          title: Text(
            languageManager.translations['deleteall'] ?? 'Delete all',
            style: TextStyle(
              fontSize: 15,
              fontFamily: 'OCRF',
              fontWeight: FontWeight.normal,
              color: Color(0xFF1B1B1B).pt,
            ),
          ),
          content: Text(
            languageManager.translations['daadmfbm'] ??
                'This will permanently remove your dfm,\nThis action cannot be undone.',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'OCRF',
              fontWeight: FontWeight.normal,
              color: Color(0xFF1B1B1B).pt,
            ),
          ),
        );
      },
    );
  }
}

class DownloadingFilesView extends StatelessWidget {
  const DownloadingFilesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFFFFFFF).pt,
      appBar: AppBar(
        toolbarHeight: 1,
        shadowColor: Colors.transparent,
        backgroundColor: const Color.fromARGB(255, 119, 144, 170),
        foregroundColor: Colors.white.pt,
        surfaceTintColor: Colors.white.pt,
        bottomOpacity: 0,
        toolbarOpacity: 0,
      ),
      body: const Dloadingfiles(),
    );
  }
}
