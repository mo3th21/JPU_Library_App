import 'package:cloud_firestore/cloud_firestore.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> saveUserData({
    required String uid,
    required String employeeNumber,
    required String email,
  }) async {
    try {
      await _firestore.collection('admin').doc(uid).set({
        'employeeNumber': employeeNumber,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
        'lastUpdated': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('admin').doc(uid).get();
      return doc.data();
    } catch (e) {
      rethrow;
    }
  }
}
