import 'package:campus_connect/features/timetable/data/models/lecture_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract interface class TimetableRemoteDatasource {
  Future<List<LectureModel>> fetchLectures(String userId);
  Future<void> upsertLecture(LectureModel lecture);
  Future<void> deleteLecture({
    required String userId,
    required String lectureId,
  });
}

class TimetableRemoteDatasourceImpl implements TimetableRemoteDatasource {
  final FirebaseFirestore _firestore;

  const TimetableRemoteDatasourceImpl(this._firestore);

  CollectionReference<Map<String, dynamic>> _lecturesCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('lectures');
  }

  @override
  Future<List<LectureModel>> fetchLectures(String userId) async {
    final snapshot = await _lecturesCollection(userId).get();

    // for (final doc in snapshot.docs) {
    //   lectures.add(LectureModel.fromFirestore(doc.data(), doc.id));
    // }

    return snapshot.docs
        .map((doc) => LectureModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<void> upsertLecture(LectureModel lecture) async {
    final docRef = _lecturesCollection(lecture.userId).doc(lecture.lectureId);
    final existing = await docRef.get();
    if (existing.exists) {
      await docRef.update(lecture.toFirestore(isCreate: false));
    } else {
      await docRef.set(lecture.toFirestore(isCreate: true));
    }
  }

  @override
  Future<void> deleteLecture({
    required String userId,
    required String lectureId,
  }) async {
    await _lecturesCollection(userId).doc(lectureId).delete();
  }
}
