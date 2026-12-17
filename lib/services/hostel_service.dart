import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/application.dart';
import '../models/room.dart';
import '../utils/validators.dart';
import 'app_exception.dart';

/// All database calls for applications, rooms and allocations.
/// Tests replace this class with a mocktail mock.
class HostelService {
  SupabaseClient get _db => Supabase.instance.client;

  /// Select used for every application query: the application, the student's
  /// reg no and the allocation with its room and hostel.
  static const String _applicationSelect =
      '*, profiles!applications_student_id_fkey(reg_no, full_name), '
      'allocations!allocations_application_id_fkey(*, rooms(room_no, hostels(name)))';

  // ---------------------------------------------------------------- student

  Future<List<Application>> getStudentApplications(String studentId) async {
    final rows = await _db
        .from('applications')
        .select(_applicationSelect)
        .eq('student_id', studentId)
        .order('created_at', ascending: false);
    return rows.map(Application.fromMap).toList();
  }

  /// Latest application of the student, or null if they never applied.
  Future<Application?> getLatestApplication(String studentId) async {
    final list = await getStudentApplications(studentId);
    return list.isEmpty ? null : list.first;
  }

  /// FR-02 / FR-03. Throws [AppException] if the duplicate rule fails.
  Future<void> submitApplication({
    required String studentId,
    required ApplicationInput input,
  }) async {
    final existing = await getStudentApplications(studentId);
    final error =
        checkDuplicateApplication(existing.map((a) => a.status).toList());
    if (error != null) throw AppException(error);

    await _db.from('applications').insert(input.toInsertMap(studentId));
  }

  /// Allocated -> Cancellation Requested. The bed is NOT released here.
  Future<void> requestCancellation(int applicationId) async {
    await _db
        .from('applications')
        .update({'status': AppStatus.cancellationRequested})
        .eq('id', applicationId)
        .eq('status', AppStatus.allocated);
  }

  // ------------------------------------------------------------------ admin

  Future<List<Application>> getAllApplications() async {
    final rows = await _db
        .from('applications')
        .select(_applicationSelect)
        .order('created_at', ascending: false);
    return rows.map(Application.fromMap).toList();
  }

  Future<Application> getApplication(int id) async {
    final row = await _db
        .from('applications')
        .select(_applicationSelect)
        .eq('id', id)
        .single();
    return Application.fromMap(row);
  }

  Future<List<Application>> getCancellationRequests() async {
    final rows = await _db
        .from('applications')
        .select(_applicationSelect)
        .eq('status', AppStatus.cancellationRequested)
        .order('created_at');
    return rows.map(Application.fromMap).toList();
  }

  Future<void> approveApplication(int id) async {
    await _db
        .from('applications')
        .update({'status': AppStatus.approved})
        .eq('id', id)
        .eq('status', AppStatus.pending);
  }

  Future<void> rejectApplication(int id, String reason) async {
    await _db
        .from('applications')
        .update({'status': AppStatus.rejected, 'rejection_reason': reason.trim()})
        .eq('id', id)
        .eq('status', AppStatus.pending);
  }

  /// Rooms with their occupancy. Pass a hostel name to filter.
  Future<List<Room>> getRooms({String? hostelName}) async {
    var query = _db.from('room_status').select();
    if (hostelName != null) query = query.eq('hostel_name', hostelName);
    final rows = await query.order('hostel_name').order('room_no');
    return rows.map(Room.fromMap).toList();
  }

  /// FR-06. Calls the assign_bed database function.
  /// Throws [AppException] with the function's error text on failure.
  Future<void> assignBed(int applicationId, int roomId) async {
    final result = await _db.rpc('assign_bed', params: {
      'p_application_id': applicationId,
      'p_room_id': roomId,
    });
    if (result != 'OK') throw AppException(result.toString());
  }

  /// FR-07. Calls the confirm_cancellation database function.
  Future<void> confirmCancellation(int applicationId) async {
    final result = await _db.rpc('confirm_cancellation', params: {
      'p_application_id': applicationId,
    });
    if (result != 'OK') throw AppException(result.toString());
  }
}
