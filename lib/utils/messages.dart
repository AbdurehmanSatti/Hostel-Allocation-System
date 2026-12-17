/// Every message shown to the user. These strings must match the SRS and the
/// test plan exactly, so change them only here.
class Messages {
  // Login (FR-01)
  static const String fieldRequired = 'This field is required';
  static const String invalidStudent = 'Invalid registration number or password';
  static const String invalidAdmin = 'Invalid admin credentials';

  // Apply for Hostel (FR-02, FR-03)
  static const String hostelPreferenceRequired = 'Hostel preference is required';
  static const String contactRequired = 'Contact number is required';
  static const String alreadyPending = 'You already have a pending application';
  static const String alreadyAllocated = 'You already have an active hostel allocation';
  static const String applicationSubmitted = 'Application submitted';

  // Extra application fields
  static const String fullNameRequired = 'Full name is required';
  static const String fatherNameRequired = "Father's name is required";
  static const String genderRequired = 'Gender is required';
  static const String cnicRequired = 'CNIC is required';
  static const String invalidCnic = 'Enter a valid CNIC (12345-1234567-1)';
  static const String departmentRequired = 'Department is required';
  static const String semesterRequired = 'Semester is required';
  static const String cgpaRequired = 'CGPA is required';
  static const String invalidCgpa = 'CGPA must be between 0.00 and 4.00';
  static const String roomTypeRequired = 'Room type is required';
  static const String expectedStayRequired = 'Expected stay is required';
  static const String guardianNameRequired = 'Guardian name is required';
  static const String guardianContactRequired = 'Guardian contact is required';
  static const String homeCityRequired = 'Home city is required';
  static const String addressRequired = 'Permanent address is required';

  // My Application
  static const String noApplication = 'You have not applied for a hostel yet';
  static const String cancellationRequested = 'Cancellation requested';

  // Admin - Applications (FR-05, FR-06)
  static const String applicationApproved = 'Application approved';
  static const String applicationRejected = 'Application rejected';
  static const String rejectionReasonRequired = 'Rejection reason is required';
  static const String roomFull = 'Room is full';
  static const String onlyApprovedCanBeAssigned =
      'Only approved applicants can be assigned a bed';
  static const String bedAssigned = 'Bed assigned successfully';
  static const String selectRoom = 'Please select a room';

  // Admin - Cancellations (FR-07)
  static const String cancellationConfirmed = 'Cancellation confirmed';

  // General
  static const String somethingWentWrong = 'Something went wrong. Please try again.';
}
