import 'package:pesums/pesums_color.dart';
import 'package:flutter/services.dart';
import 'package:pesums/Tabs/allTabs.dart';
import 'package:flutter/material.dart';
import 'package:pesums/Tabs/modeloTabs.dart' hide Tabsms;
import 'package:pesums/Tabs/databaseoTabs.dart';
// ignore_for_file: file_names

// ignore_for_file: prefer_const_constructors_in_immutables

// ignore_for_file: use_key_in_widget_constructors

// ignore_for_file: use_build_context_synchronously

class EditTabs extends StatefulWidget {
  final TabsDatabase myDatabase;
  final Tabsms employee;
  EditTabs({
    super.key,
    required this.myDatabase,
    required this.employee,
  });

  @override
  State<EditTabs> createState() => _EditTabsState();
}

class _EditTabsState extends State<EditTabs> {
  //
  bool isFemale = false;
  final FocusNode _focusNode = FocusNode();
  final TextEditingController idController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController urlController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    //

    idController.text = '${widget.employee.id}';
    nameController.text = widget.employee.tabsName!;
    urlController.text = widget.employee.tabsUrl!;

    //
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Employee'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              const SizedBox(height: 10),
              // Emp Id
              TextField(
                enabled: false,
                controller: idController,
                focusNode: _focusNode,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Employee Id',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              // Emp Name
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  hintText: 'Employee Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              // Emp Url
              TextField(
                controller: urlController,
                decoration: const InputDecoration(
                  hintText: 'Employee Url',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              // Emp Gender
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Text(
                        'Male',
                        style: TextStyle(
                          fontWeight:
                              isFemale ? FontWeight.normal : FontWeight.normal,
                          color: isFemale ? Colors.grey.pt : Colors.blue,
                        ),
                      ),
                      Icon(
                        Icons.male,
                        color: isFemale ? Colors.grey.pt : Colors.blue,
                      ),
                    ],
                  ),
                  Switch(
                      value: isFemale,
                      onChanged: (newValue) {
                        //
                        setState(() {
                          isFemale = newValue;
                        });
                        //
                      }),
                  Row(
                    children: [
                      Text(
                        'Female',
                        style: TextStyle(
                          fontWeight:
                              isFemale ? FontWeight.normal : FontWeight.normal,
                          color: isFemale ? Colors.pink : Colors.grey.pt,
                        ),
                      ),
                      Icon(
                        Icons.male,
                        color: isFemale ? Colors.pink : Colors.grey.pt,
                      ),
                    ],
                  ),
                ],
              ),
              //
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                      onPressed: () async {
                        ByteData byteData = await rootBundle.load('img/gg.png');
                        Uint8List defaultImage = byteData.buffer.asUint8List();

                        ByteData byteDatafi =
                            await rootBundle.load('img/gg.png');
                        Uint8List defaultImagefi =
                            byteDatafi.buffer.asUint8List();
                        Tabsms tab1 = Tabsms(
                          tabsName: nameController.text,
                          tabsUrl: urlController.text,
                          favico: defaultImagefi,
                          tabsLoadedpage: defaultImage,
                        );

                        await widget.myDatabase.updateTab(tab1);

                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              backgroundColor: Colors.orange,
                              content: Text('${tab1.tabsName} updated.')));
                          Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) => TabsHomePage(
                                  url: null,
                                ),
                              ),
                              (route) => false);
                        }
                        //
                      },
                      child: const Text('Update')),
                  ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey),
                      onPressed: () {
                        //
                        idController.text = '';
                        nameController.text = '';
                        urlController.text = '';
                        isFemale = false;
                        setState(() {});
                        _focusNode.requestFocus();
                        //
                      },
                      child: const Text('Reset')),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
