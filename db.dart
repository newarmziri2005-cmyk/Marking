import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class Db {
  static final _fs = FirebaseFirestore.instance;

  static Future<String?> role(String uid) async {
    final d = await _fs.collection('users').doc(uid).get();
    return d.data()?['role'] as String?;
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> items() =>
      _fs.collection('items').orderBy('name').snapshots();

  static Future<DocumentSnapshot<Map<String, dynamic>>> item(String barcode) =>
      _fs.collection('items').doc(barcode).get();

  // نرخێ کڕینێ تنێ بۆ خودانی دیارە (د private دا)
  static Future<double?> buyPrice(String barcode) async {
    final d = await _fs.collection('items').doc(barcode).collection('private').doc('cost').get();
    return (d.data()?['buyPrice'] as num?)?.toDouble();
  }

  static Future<String> upload(File f, String path) async {
    final ref = FirebaseStorage.instance.ref(path);
    await ref.putFile(f);
    return ref.getDownloadURL();
  }

  static Future<void> saveItem({
    required String barcode,
    required String name,
    required double sell,
    required double buy,
    required int shop,
    required int warehouse,
    DateTime? expiry,
    String? photoUrl,
    String? barcodePhotoUrl,
  }) async {
    final ref = _fs.collection('items').doc(barcode);
    final old = await ref.get();
    final b = _fs.batch();
    b.set(
      ref,
      {
        'barcode': barcode,
        'name': name,
        'sellPrice': sell,
        'stockShop': shop,
        'stockWarehouse': warehouse,
        'expiry': expiry == null ? null : Timestamp.fromDate(expiry),
        if (photoUrl != null) 'photoUrl': photoUrl,
        if (barcodePhotoUrl != null) 'barcodePhotoUrl': barcodePhotoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
        if (!old.exists) 'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    b.set(ref.collection('private').doc('cost'), {'buyPrice': buy});
    final oldSell = (old.data()?['sellPrice'] as num?)?.toDouble();
    if (!old.exists || oldSell != sell) {
      b.set(ref.collection('priceHistory').doc(),
          {'sell': sell, 'at': FieldValue.serverTimestamp()});
    }
    await b.commit();
  }

  static Future<void> deleteItem(String barcode) =>
      _fs.collection('items').doc(barcode).delete();

  static Stream<QuerySnapshot<Map<String, dynamic>>> history(String barcode) => _fs
      .collection('items').doc(barcode).collection('priceHistory')
      .orderBy('at', descending: true).snapshots();

  static Stream<QuerySnapshot<Map<String, dynamic>>> users() =>
      _fs.collection('users').snapshots();
}
