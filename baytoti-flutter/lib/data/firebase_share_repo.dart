import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Maps a short numeric share code to a Firestore `lists/{listId}`. The main
/// [ListRepository] uses this to let users join via a 4- or 6-digit code
/// without exposing the raw list id.
class FirebaseShareRepo {
  FirebaseShareRepo({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  static const _collection = 'baytotiShareCodes';

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Sign in to share via Firebase.');
    return uid;
  }

  /// Allocates a fresh 4-digit code that resolves to [listId].
  Future<String> createCode(String listId) => _allocate(listId, 4);

  /// Allocates a fresh 6-digit code that resolves to [listId].
  Future<String> createCode6(String listId) => _allocate(listId, 6);

  Future<String> _allocate(String listId, int digits) async {
    final target = listId.trim();
    if (target.isEmpty) {
      throw ArgumentError('List id is required.');
    }
    final uid = _uid;
    final random = Random.secure();
    final modulus = 1 << (digits * 4);
    final maxValue = _pow10(digits);
    for (var attempt = 0; attempt < 20; attempt++) {
      final n = (random.nextInt(modulus) % maxValue);
      final code = n.toString().padLeft(digits, '0');
      final doc = _firestore.collection(_collection).doc(code);
      final created = await _firestore.runTransaction((tx) async {
        if ((await tx.get(doc)).exists) return false;
        tx.set(doc, {
          'listId': target,
          'createdBy': uid,
          'length': digits,
        });
        return true;
      });
      if (created) return code;
    }
    throw StateError('Could not reserve a quick code. Try again.');
  }

  int _pow10(int n) {
    var v = 1;
    for (var i = 0; i < n; i++) {
      v *= 10;
    }
    return v;
  }

  /// Returns the list id mapped to [code], or null if not found. Accepts any
  /// all-digit input between 4 and 8 chars.
  Future<String?> resolveCode(String code) async {
    final trimmed = code.trim();
    if (!RegExp(r'^[0-9]{4,8}$').hasMatch(trimmed)) return null;
    final snap = await _firestore
        .collection(_collection)
        .doc(trimmed)
        .get(const GetOptions(source: Source.server));
    return snap.data()?['listId'] as String?;
  }

  /// Revokes an existing short-code so it can no longer be redeemed.
  Future<void> revokeCode(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return;
    await _firestore.collection(_collection).doc(trimmed).delete();
  }
}