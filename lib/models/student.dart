/// A row of the `profiles` table. Used for both students and admins.
/// The extra fields are used to prefill the application form.
class Student {
  final String id;
  final String role; // 'student' or 'admin'
  final String? regNo; // students only
  final String? username; // admins only
  final String? fullName;
  final String? fatherName;
  final String? gender;
  final String? cnic;
  final String? department;
  final int? semester;
  final double? cgpa;
  final String? guardianName;
  final String? guardianContact;
  final String? homeCity;
  final String? permanentAddress;

  Student({
    required this.id,
    required this.role,
    this.regNo,
    this.username,
    this.fullName,
    this.fatherName,
    this.gender,
    this.cnic,
    this.department,
    this.semester,
    this.cgpa,
    this.guardianName,
    this.guardianContact,
    this.homeCity,
    this.permanentAddress,
  });

  bool get isAdmin => role == 'admin';

  String get displayName => fullName ?? regNo ?? username ?? '';

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as String,
      role: map['role'] as String,
      regNo: map['reg_no'] as String?,
      username: map['username'] as String?,
      fullName: map['full_name'] as String?,
      fatherName: map['father_name'] as String?,
      gender: map['gender'] as String?,
      cnic: map['cnic'] as String?,
      department: map['department'] as String?,
      semester: map['semester'] as int?,
      cgpa: (map['cgpa'] as num?)?.toDouble(),
      guardianName: map['guardian_name'] as String?,
      guardianContact: map['guardian_contact'] as String?,
      homeCity: map['home_city'] as String?,
      permanentAddress: map['permanent_address'] as String?,
    );
  }
}
