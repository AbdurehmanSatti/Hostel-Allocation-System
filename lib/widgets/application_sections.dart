import 'package:flutter/material.dart';

import '../models/application.dart';
import '../utils/ui_helpers.dart';
import 'key_value.dart';

/// All fields of an application as key-value sections.
/// Used by My Application (student) and Application Details (admin).
class ApplicationSections extends StatelessWidget {
  final Application app;

  const ApplicationSections(this.app, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DetailSection(title: 'Personal', rows: [
          InfoRow('Registration No', app.regNo),
          InfoRow('Full Name', app.fullName),
          InfoRow("Father's Name", app.fatherName),
          InfoRow('Gender', app.gender),
          InfoRow('CNIC', app.cnic),
        ]),
        DetailSection(title: 'Academic', rows: [
          InfoRow('Department', app.department),
          InfoRow('Semester', app.semester?.toString() ?? ''),
          InfoRow('CGPA', app.cgpa?.toStringAsFixed(2) ?? ''),
        ]),
        DetailSection(title: 'Hostel', rows: [
          InfoRow('Hostel Preference', app.hostelPreference),
          InfoRow('Room Type', app.roomType),
          InfoRow('Expected stay',
              app.expectedStay == null ? '' : '${app.expectedStay} semesters'),
          InfoRow('Applied on', formatDate(app.createdAt)),
        ]),
        DetailSection(title: 'Contact', rows: [
          InfoRow('Contact Number', app.contact),
          InfoRow('Guardian Name', app.guardianName),
          InfoRow('Guardian Contact', app.guardianContact),
          InfoRow('Home City', app.homeCity),
          InfoRow('Permanent Address', app.permanentAddress),
        ]),
        DetailSection(title: 'Other', rows: [
          InfoRow('Medical / special needs', app.medicalNeeds ?? 'None'),
        ]),
      ],
    );
  }
}
