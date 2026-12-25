import 'package:pesums/pesums_color.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pesums/sqfLite_History/historyDatabase.dart';
import 'package:pesums/sqfLite_History/historyModel.dart';

class AddHistory extends StatefulWidget {
  const AddHistory({super.key});

  @override
  State<AddHistory> createState() => _AddHistoryState();
}

class _AddHistoryState extends State<AddHistory> {

  final Historydatabase myDatabase=Historydatabase();

  final Historydatabase _myDatabase = Historydatabase();
  int count = 0;
  List<Historymodel> historys = List.empty(growable: true);
  getDataFromDb() async {
    //
    await _myDatabase.initializeDatabase();
    List<Map<String, Object?>> map = await _myDatabase.getHistoryList();
    for (int i = 0; i < map.length; i++) {
      //
      historys.add(Historymodel.toEmp(map[i]));
      //
    }
    setState(() {});
    //
  }

  bool isFico = false;
  final FocusNode _focusNode = FocusNode();
  final TextEditingController idController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController uRLController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Employee'),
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
                  hintText: 'Website Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                maxLines: 1,
                onChanged: (value) async {
  Uint8List? faviconBytes;

                  if (value.contains('https')) {
                    Historymodel employee = Historymodel(
                        // id: historys.length + 1,
                        hstryName: nameController.text,
                        hstryUrl: uRLController.text,
                        favico: faviconBytes,
                        );
                    await myDatabase.insertHistory(employee);
                  }
                },
                controller: uRLController,
                decoration: const InputDecoration(
                  hintText: 'Website Url',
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
                              isFico ? FontWeight.normal : FontWeight.normal,
                          color: isFico ? Colors.grey.pt : Colors.blue,
                        ),
                      ),
                      Icon(
                        Icons.male,
                        color: isFico ? Colors.grey.pt : Colors.blue,
                      ),
                    ],
                  ),
                  Switch(
                      value: isFico,
                      onChanged: (newValue) {
                        //
                        setState(() {
                          isFico = newValue;
                        });
                        //
                      }),
                  Row(
                    children: [
                      Text(
                        'Female',
                        style: TextStyle(
                          fontWeight:
                              isFico ? FontWeight.normal : FontWeight.normal,
                          color: isFico ? Colors.pink : Colors.grey.pt,
                        ),
                      ),
                      Icon(
                        Icons.male,
                        color: isFico ? Colors.pink : Colors.grey.pt,
                      ),
                    ],
                  ),
                ],
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                      onPressed: () async {
                    Uint8List? faviconBytes;

               
                    Historymodel employee = Historymodel(
                        // id: historys.length + 1,
                        hstryName: nameController.text,
                        hstryUrl: uRLController.text,
                        favico: faviconBytes,
                        );
                    await myDatabase.insertHistory(employee);
                
                      },
                      child: const Text('Add')),

                  // ElevatedButton(
                  //     style: ElevatedButton.styleFrom(
                  //         backgroundColor: Colors.blueGrey),
                  //     onPressed: () {
                  //       //
                  //       idController.text = '';
                  //       nameController.text = '';
                  //       uRLController.text = '';
                  //       isFico = false;
                  //       setState(() {});
                  //       _focusNode.requestFocus();
                  //       //
                  //     },
                  //     child: const Text('Reset')),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
