class Students {
  Students(
      {required this.name,
      required this.age,
      required this.dob,
      required this.docId});

  String name;
  String age;
  String dob;
  String docId;

  factory Students.fromJson(String id, Map<String, dynamic> json) {
    return Students(
      docId: id,
      name: json['name'] as String,
      age: json['age'] as String,
      dob: json['dob'] as String,
    );
  }
}




 









