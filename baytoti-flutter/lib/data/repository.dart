import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../ui/name_prompt.dart';
import 'firebase_share_repo.dart';
import 'models.dart';

/// Firestore-backed list repository. The entire app runs on this: lists live
/// at `/lists/{listId}`, with `purchases` and `wishes` subcollections. All
/// `watch*` methods stream realtime updates via Firestore snapshots; no
/// polling and no [refresh] round-trip is required.
///
/// Access is open-by-listId — anyone who knows the id (or a share-code that
/// resolves to it) can read and write. Short-code mapping goes through
/// [FirebaseShareRepo] which stores `code → listId` under `baytotiShareCodes`.
class ListRepository {
  ListRepository({
    FirebaseFirestore? firestore,
    FirebaseShareRepo? share,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _share = share ?? FirebaseShareRepo();

  final FirebaseFirestore _db;
  final FirebaseShareRepo _share;

  static String generateId([int length = 10]) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final r = Random.secure();
    return List.generate(length, (_) => chars[r.nextInt(chars.length)]).join();
  }

  static String generateInviteCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    return List.generate(6, (_) => chars[r.nextInt(chars.length)]).join();
  }

  CollectionReference<Map<String, dynamic>> get _lists => _db.collection('lists');
  DocumentReference<Map<String, dynamic>> _list(String id) => _lists.doc(id);
  CollectionReference<Map<String, dynamic>> _purchases(String id) =>
      _list(id).collection('purchases');
  CollectionReference<Map<String, dynamic>> _wishes(String id) =>
      _list(id).collection('wishes');

  /// Kept for API compatibility with the old HTTP repo; realtime streams
  /// already deliver changes, so there's nothing to re-poll.
  Future<void> refresh(String listId) async {}

  // ─── Lists ────────────────────────────────────────────────────────────────

  Future<ShoppingList> createList({String? name, String? ownerName}) async {
    final owner = ownerName ?? await DisplayName.get();
    final id = generateId();
    final code = generateInviteCode();
    final data = <String, dynamic>{
      'id': id,
      'name': (name != null && name.isNotEmpty) ? name : 'بيت العائلة',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'ownerName': owner,
      'members': [owner],
      'inviteCode': code,
    };
    await _list(id).set(data);
    return ShoppingList.fromJson(data);
  }

  Future<ShoppingList?> getList(String listId) async {
    final snap = await _list(listId).get();
    if (!snap.exists) return null;
    return ShoppingList.fromJson(snap.data()!);
  }

  Future<ShoppingList> getOrCreate(String listId, {String? defaultName}) async {
    final existing = await getList(listId);
    if (existing != null) return existing;
    return createList(name: defaultName);
  }

  Future<ShoppingList?> findByInviteCode(String code) async {
    final trimmed = code.trim().toUpperCase();
    if (trimmed.isEmpty) return null;
    final q =
        await _lists.where('inviteCode', isEqualTo: trimmed).limit(1).get();
    if (q.docs.isEmpty) return null;
    return ShoppingList.fromJson(q.docs.first.data());
  }

  /// Resolves [code] to a list and adds the current user as a member.
  /// Accepts short digit-only share codes (via [FirebaseShareRepo]) and the
  /// legacy 6-character alphanumeric `inviteCode` stored on the list doc.
  Future<ShoppingList?> joinViaCode(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return null;

    String? listId;
    if (RegExp(r'^[0-9]{4,8}$').hasMatch(trimmed)) {
      try {
        listId = await _share.resolveCode(trimmed);
      } catch (_) {
        listId = null;
      }
    }
    if (listId == null) {
      final match = await findByInviteCode(trimmed);
      if (match == null) return null;
      listId = match.id;
    }

    final name = await DisplayName.get();
    await _list(listId).update({
      'members': FieldValue.arrayUnion([name]),
    });
    return getList(listId);
  }

  Future<void> removeMember(String listId, String memberName) async {
    await _list(listId).update({
      'members': FieldValue.arrayRemove([memberName]),
    });
  }

  Future<void> renameList(String listId, String name) async {
    await _list(listId).update({'name': name});
  }

  // ─── Watchers (realtime) ──────────────────────────────────────────────────

  Stream<ShoppingList?> watchList(String listId) {
    return _list(listId).snapshots().map((snap) {
      if (!snap.exists) return null;
      return ShoppingList.fromJson(snap.data()!);
    });
  }

  Stream<List<Purchase>> watchPurchases(
    String listId, {
    bool includeArchived = false,
  }) {
    return _purchases(listId).snapshots().map((snap) {
      final items =
          snap.docs.map((d) => Purchase.fromJson(d.data())).toList();
      final filtered =
          includeArchived ? items : items.where((p) => !p.archived).toList();
      filtered.sort((a, b) => b.date.compareTo(a.date));
      return filtered;
    });
  }

  Stream<List<Purchase>> watchArchive(String listId) {
    return _purchases(listId)
        .where('archived', isEqualTo: true)
        .snapshots()
        .map((snap) {
      final items =
          snap.docs.map((d) => Purchase.fromJson(d.data())).toList();
      items.sort((a, b) => b.date.compareTo(a.date));
      return items;
    });
  }

  Stream<List<ProductStat>> watchTopStats(String listId, {int limit = 10}) {
    return _purchases(listId).snapshots().map((snap) {
      final counts = <String, int>{};
      final lastUsed = <String, DateTime>{};
      for (final doc in snap.docs) {
        final p = Purchase.fromJson(doc.data());
        final name = p.itemName.trim();
        if (name.isEmpty) continue;
        counts[name] = (counts[name] ?? 0) + 1;
        final prev = lastUsed[name];
        if (prev == null || p.date.isAfter(prev)) lastUsed[name] = p.date;
      }
      final stats = counts.entries
          .map(
            (e) => ProductStat(
              id: e.key,
              name: e.key,
              count: e.value,
              lastUsed: lastUsed[e.key],
            ),
          )
          .toList();
      stats.sort((a, b) {
        if (a.count != b.count) return b.count.compareTo(a.count);
        final al = a.lastUsed ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bl = b.lastUsed ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bl.compareTo(al);
      });
      return stats.take(limit).toList();
    });
  }

  // ─── Purchases ────────────────────────────────────────────────────────────

  Future<void> addPurchase(String listId, Purchase p) async {
    await _purchases(listId).doc(p.id).set(p.toJson());
  }

  Future<void> updatePurchase(String listId, Purchase p) async {
    await _purchases(listId).doc(p.id).set(p.toJson());
  }

  Future<void> archivePurchase(String listId, String id, bool archived) async {
    await _purchases(listId).doc(id).update({'archived': archived});
  }

  Future<void> archiveOlderThan(String listId, DateTime cutoff) async {
    final cutoffIso = cutoff.toUtc().toIso8601String();
    final snap = await _purchases(listId).get();
    final batch = _db.batch();
    var touched = 0;
    for (final doc in snap.docs) {
      final data = doc.data();
      final dateStr = data['date'] as String?;
      if (dateStr == null) continue;
      final isArchived = data['archived'] == true;
      if (!isArchived && dateStr.compareTo(cutoffIso) < 0) {
        batch.update(doc.reference, {'archived': true});
        touched++;
      }
    }
    if (touched > 0) await batch.commit();
  }

  Future<void> deletePurchase(String listId, String id) async {
    await _purchases(listId).doc(id).delete();
  }

  // ─── Wishlist ─────────────────────────────────────────────────────────────

  Stream<List<WishItem>> watchWishlist(String listId) {
    return _wishes(listId).snapshots().map((snap) {
      final items =
          snap.docs.map((d) => WishItem.fromJson(d.data())).toList();
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    });
  }

  Future<void> addWish(String listId, WishItem w) async {
    await _wishes(listId).doc(w.id).set(w.toJson());
  }

  Future<void> deleteWish(String listId, String id) async {
    await _wishes(listId).doc(id).delete();
  }
}