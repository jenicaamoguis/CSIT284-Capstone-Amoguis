
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/class_schedule.dart';

class ScheduleService {
  final CollectionReference<Map<String, dynamic>> _schedules =
      FirebaseFirestore.instance.collection('class_schedules');

  // CREATE
  Future<String> addSchedule(ClassSchedule schedule) async {
    final docRef = await _schedules.add(_scheduleToMap(schedule));
    return docRef.id;
  }

  // READ ALL
  Stream<List<ClassSchedule>> getSchedules() {
    return _schedules.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return _scheduleFromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // UPDATE
  Future<void> updateSchedule(
    String documentId,
    ClassSchedule schedule,
  ) async {
    await _schedules.doc(documentId).update(_scheduleToMap(schedule));
  }

  // DELETE
  Future<void> deleteSchedule(String documentId) async {
    await _schedules.doc(documentId).delete();
  }

  // SEED INITIAL SCHEDULES
  Future<void> seedInitialSchedulesIfEmpty(
    List<ClassSchedule> schedules,
  ) async {
    final snapshot = await _schedules.limit(1).get();

    if (snapshot.docs.isNotEmpty) {
      return;
    }

    final batch = FirebaseFirestore.instance.batch();

    for (final schedule in schedules) {
      final document = _schedules.doc();
      batch.set(document, _scheduleToMap(schedule));
    }

    await batch.commit();
  }

  // CONVERT SCHEDULE TO FIRESTORE DATA
  Map<String, dynamic> _scheduleToMap(ClassSchedule schedule) {
    return {
      'subjectCode': schedule.subjectCode,
      'descriptiveTitle': schedule.descriptiveTitle,
      'section': schedule.section,
      'room': schedule.room,
      'instructor': schedule.instructor,
      'isOnline': schedule.isOnline,
      'classType': schedule.classType,
      'dayOfWeek': schedule.dayOfWeek,
      'startTime': schedule.startTime,
      'endTime': schedule.endTime,
      'startHour': schedule.startHour,
      'startMinute': schedule.startMinute,
      'endHour': schedule.endHour,
      'endMinute': schedule.endMinute,
    };
  }

  // CONVERT FIRESTORE DATA TO SCHEDULE
  ClassSchedule _scheduleFromMap(
    Map<String, dynamic> data,
    String documentId,
  ) {
    return ClassSchedule(
      documentId: documentId,
      subjectCode: data['subjectCode'] as String,
      descriptiveTitle: data['descriptiveTitle'] as String,
      section: data['section'] as String,
      room: data['room'] as String,
      instructor: data['instructor'] as String,
      isOnline: data['isOnline'] as bool,
      classType: data['classType'] as String,
      dayOfWeek: (data['dayOfWeek'] as num).toInt(),
      startTime: data['startTime'] as String,
      endTime: data['endTime'] as String,
      startHour: (data['startHour'] as num).toInt(),
      startMinute: (data['startMinute'] as num).toInt(),
      endHour: (data['endHour'] as num).toInt(),
      endMinute: (data['endMinute'] as num).toInt(),
    );
  }
}
