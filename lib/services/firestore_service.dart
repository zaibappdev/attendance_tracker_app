import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_records.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<AttendanceRecords>> getAttendanceRecords(String userId) {
    // get attendance record
    return _firestore
        .collection('attendance')
        .where('user_id', isEqualTo: userId)
        .orderBy('check_in_time', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map(
                (doc) =>
                    AttendanceRecords.fromJson({...doc.data(), 'id': doc.id}),
              )
              .toList();
        });
  }

  // today's attendance record (real-time screen)
  Stream<AttendanceRecords?> getTodayRecordStream(String userId) {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(Duration(days: 1));

    return _firestore
        .collection('attendance')
        .where('user_id', isEqualTo: userId)
        .orderBy('check_in_time', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) {
          // filter today record on client side
          for (var doc in snapshot.docs) {
            final data = doc.data();
            final checkInTime = DateTime.parse(data['check_in_time'] as String);

            if (checkInTime.isAfter(startOfDay) &&
                checkInTime.isBefore(endOfDay)) {
              return AttendanceRecords.fromJson({...data, 'id': doc.id});
            }
          }

          return null;
        });
  }

  Future<AttendanceRecords?> getTodayRecord(String userId) async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(Duration(days: 1));

    final querySnapshot = await _firestore
        .collection('attendance')
        .where('user_id', isEqualTo: userId)
        .where('date', isGreaterThan: Timestamp.fromDate(startOfDay))
        .where('date', isLessThan: Timestamp.fromDate(endOfDay))
        .get();

    if (querySnapshot.docs.isEmpty) return null;

    return AttendanceRecords.fromJson({
      ...querySnapshot.docs.first.data(),
      'id': querySnapshot.docs.first.id,
    });
  }

  // create new attendance record
  Future<String> createAttendanceRecord(AttendanceRecords record) async {
    final docRef = await _firestore
        .collection('attendance')
        .add(record.toJson());
    return docRef.id;
  }

  // update existing attendance record
  Future<void> updateAttendanceRecord(AttendanceRecords record) async {
    await _firestore
        .collection('attendance')
        .doc(record.id)
        .update(record.toJson());
  }

  // create or update attendance record
  Future<void> saveAttendanceRecord(AttendanceRecords record) async {
    if (record.id == '1' || record.id.isEmpty) {
      // new record for creating auto generated ID
      await createAttendanceRecord(record);
    } else {
      // update existing record
      await updateAttendanceRecord(record);
    }
  }
}
