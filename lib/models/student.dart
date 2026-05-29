class Student {
  final String fullName;
  final String phoneNumber;
  final Map<String, String> hostelDetails;

  Student({
    required this.fullName,
    required this.phoneNumber,
    required this.hostelDetails,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      fullName: json['fullName'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      hostelDetails: Map<String, String>.from(json['hostelDetails'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'hostelDetails': hostelDetails,
    };
  }
}