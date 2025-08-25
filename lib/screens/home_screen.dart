import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mycrude/models/fetchdata.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _dobController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _nameController.dispose();

    super.dispose();
  }

  void updateStudent(String docId, String name, String age, String dob) {
    FirebaseFirestore.instance.collection('ist').doc(docId).update({
      'name': name,
      'age': age,
      'dob': dob,
    }).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student updated successfully!')),
      );
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update student: $error')),
      );
      // Handle error
    });
  }

  void addStudent() {
    showModalBottomSheet(
        context: context,
        builder: (context) {
          return Container(
            margin: const EdgeInsets.fromLTRB(10, 10, 20, 50),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    hintText: 'Enter your name',
                  ),
                ),
                TextField(
                  controller: _ageController,
                  decoration: const InputDecoration(
                    labelText: 'Age',
                    hintText: 'Enter your age',
                  ),
                ),
                TextField(
                  controller: _dobController,
                  decoration: const InputDecoration(
                    labelText: 'Dob',
                    hintText: 'Type your dob',
                  ),
                ),
                const SizedBox(
                  height: 100,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                        onPressed: () {}, child: const Text('Cancel')),
                    ElevatedButton(
                        onPressed: () {
                          FirebaseFirestore.instance.collection('ist').add({
                            'name': _nameController.text,
                            'age': _ageController.text,
                            'dob': _dobController.text,
                          });
                          Navigator.pop(context);
                        },
                        child: const Text('Save'))
                  ],
                )
              ],
            ),
          );
        });
  }

  void deleteStudent (String docId) {
    FirebaseFirestore.instance.collection('ist').doc(docId).delete().then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student deleted successfully!')),
      );
    }).catchError((error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete student: $error')),
      );
      // Handle error
    });

  }


  // // Function to delete a student
  // void deleteStudent(String docId) {
  //   FirebaseFirestore.instance.collection('students').doc(docId).delete().then((_) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Student deleted successfully!')),
  //     );
  //   }).catchError((error) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Failed to delete student: $error')),
  //     );
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Directory'),
      ),

      body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('ist').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(child: Text('Data not found'));
            }

            final students = snapshot.data!.docs
                .map((doc) => Students.fromJson(
                    doc.id, doc.data() as Map<String, dynamic>))
                .toList();

            return SingleChildScrollView(
              child: Column(
                children: students.map((student) {
                  return Card(
                    margin: const EdgeInsets.all(8.0),
                    child: ListTile(
                      title: Text(student.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Age: ${student.age}'),
                          Text('DOB: ${student.dob}'),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                              onPressed: () {
                                showModalBottomSheet(
                                    context: context,
                                    builder: (context) {
                                      final nameController =
                                          TextEditingController(
                                              text: student.name);
                                      final ageController =
                                          TextEditingController(
                                              text: student.age);
                                      final dobController =
                                          TextEditingController(
                                              text: student.dob);

                                      return Container(
                                        padding: EdgeInsets.all(20),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          children: [
                                            TextField(
                                              controller: nameController,
                                              decoration: const InputDecoration(
                                                hintText: 'Enter your name',
                                                labelText: 'Name',
                                              ),
                                            ),
                                            TextField(
                                              controller: ageController,
                                              decoration: const InputDecoration(
                                                hintText: 'age',
                                                labelText: 'Age',
                                              ),
                                            ),
                                            TextField(
                                              controller: dobController,
                                              decoration: const InputDecoration(
                                                hintText: 'dob',
                                                labelText: 'dob',
                                              ),
                                            ),
                                            const SizedBox(
                                              height: 20,
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              children: [
                                                ElevatedButton(
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                    child:
                                                        const Text('Cancel')),
                                                ElevatedButton(
                                                    onPressed: () {
                                                      updateStudent(
                                                          student.docId,
                                                          nameController.text,
                                                          ageController.text,
                                                          dobController.text);

                                                          Navigator.pop(context);
                                                    },
                                                    child: Text('Update Now'))
                                              ],
                                            )
                                          ],
                                        ),
                                      );
                                    });
                              },
                              icon: const Icon(
                                Icons.edit,
                                color: Color.fromARGB(255, 15, 240, 7),
                              )),


                              IconButton(onPressed: (){
                                deleteStudent(student.docId);


                              }, icon: Icon(Icons.delete,color:Colors.red))
                        ],
                      ),

                      //  trailing: Row(
                      //     mainAxisSize: MainAxisSize.min,
                      //     children: [
                      //       IconButton(
                      //         icon: const Icon(Icons.edit),
                      //         onPressed: () {
                      //           showModalBottomSheet(
                      //             context: context,
                      //             builder: (context) {
                      //               final nameController =
                      //                   TextEditingController(text: student.name);
                      //               final ageController = TextEditingController(
                      //                   text: student.age.toString());
                      //               final dobController =
                      //                   TextEditingController(text: student.dob);

                      //               return Container(
                      //                 padding: const EdgeInsets.all(16.0),
                      //                 child: Column(
                      //                   mainAxisSize: MainAxisSize.min,
                      //                   children: [
                      //                     TextField(
                      //                       controller: nameController,
                      //                       decoration: const InputDecoration(
                      //                         labelText: 'Name',
                      //                       ),
                      //                     ),
                      //                     TextField(
                      //                       controller: ageController,
                      //                       decoration: const InputDecoration(
                      //                         labelText: 'Age',
                      //                       ),
                      //                       keyboardType: TextInputType.number,
                      //                     ),
                      //                     TextField(
                      //                       controller: dobController,
                      //                       decoration: const InputDecoration(
                      //                         labelText: 'DOB',
                      //                       ),
                      //                     ),
                      //                     const SizedBox(height: 16),
                      //                     ElevatedButton(
                      //                       onPressed: () {
                      //                         updateStudent(
                      //                           student.docId,
                      //                           nameController.text,
                      //                           int.tryParse(ageController.text) ?? 0,
                      //                           dobController.text,
                      //                         );
                      //                         Navigator.pop(context);
                      //                       },
                      //                       child: const Text('Update'),
                      //                     ),
                      //                   ],
                      //                 ),
                      //               );
                      //             },
                      //           );
                      //         },
                      //       ),
                      //       IconButton(
                      //         icon: const Icon(Icons.delete),
                      //         onPressed: () {
                      //           deleteStudent(student.docId);
                      //         },
                      //       ),
                      //     ],
                      //   ),
                    ),
                  );
                }).toList(),
              ),
            );
          }),

      //  );

      // }

      // ),
      floatingActionButton: FloatingActionButton(
        onPressed: addStudent,
        child: const Icon(Icons.save),
      ),
    );
  }
}

