class UserModel {
  final String uid;
  final String name;
  final String rollNo;
  final Map<String, dynamic> laptopDetails; // {brand: "Dell", serial: "123"}
  final String photoUrl;
  final String role; // 'student' or 'guard' - helpful for UI logic
  final String mobileNumber;
  final String hostelName;
  final String roomNo;
  final bool isDisabled;

  bool get isAdmin => role == 'admin';

  UserModel({
    required this.uid,
    required this.name,
    required this.rollNo,
    required this.laptopDetails,
    required this.photoUrl,
    this.role = 'student',
    this.mobileNumber = '',
    this.hostelName = '',
    this.roomNo = '',
    this.isDisabled = false,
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
      hostelName: data['hostelName'] ?? '',
      roomNo: data['roomNo'] ?? '',
      isDisabled: data['isDisabled'] ?? false,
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
      'hostelName': hostelName,
      'roomNo': roomNo,
      'isDisabled': isDisabled,
    };
  }
}
