class UserModel {
  final String uid;
  final String name;
  final String rollNo;
  final Map<String, dynamic> laptopDetails; // {brand: "Dell", serial: "123"}
  final String photoUrl;
  final String role; // 'student' or 'guard' - helpful for UI logic
  final String mobileNumber;

  UserModel({
    required this.uid,
    required this.name,
    required this.rollNo,
    required this.laptopDetails,
    required this.photoUrl,
    this.role = 'student',
    this.mobileNumber = '',
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      name: data['name'] ?? '',
      rollNo: data['rollNo'] ?? '',
      laptopDetails: data['laptopDetails'] ?? {},
      photoUrl: data['photoUrl'] ?? '',
      role: data['role'] ?? 'student',
      mobileNumber: data['mobileNumber'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'rollNo': rollNo,
      'laptopDetails': laptopDetails,
      'photoUrl': photoUrl,
      'role': role,
      'mobileNumber': mobileNumber,
    };
  }
}
