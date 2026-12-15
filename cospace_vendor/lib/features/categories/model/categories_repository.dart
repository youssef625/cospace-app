import 'package:cospace_vendor/core/services/firebase_service.dart';
import 'package:cospace_vendor/features/categories/model/category_model.dart';

class DuplicateCategoryException implements Exception {
  const DuplicateCategoryException();

  @override
  String toString() => 'A category with this name already exists.';
}

class CategoriesRepository {
  final FirebaseService _firebaseService;

  CategoriesRepository({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService.instance;

  static const List<CategoryModel> defaultCategories = [
    CategoryModel(id: 'cat_study', name: 'Silent Study Rooms'),
    CategoryModel(id: 'cat_podcast', name: 'Podcast Studios'),
    CategoryModel(id: 'cat_conference', name: 'Executive Conference Rooms'),
  ];

  static final List<CategoryModel> _localCache = List.of(defaultCategories);

  Future<void> seedDefaultCategoriesIfEmpty() async {
    if (!_firebaseService.isInitialized) return;
    try {
      final snapshot = await _firebaseService.categoriesRef.limit(1).get();
      if (snapshot.docs.isEmpty) {
        final batch = _firebaseService.firestore.batch();
        for (final cat in defaultCategories) {
          final doc = _firebaseService.categoriesRef.doc(cat.id);
          batch.set(doc, {'id': cat.id, 'name': cat.name});
        }
        await batch.commit();
      }
    } catch (_) {}
  }

  Stream<List<CategoryModel>> getCategoriesStream() {
    if (!_firebaseService.isInitialized) {
      return Stream.value(List.of(_localCache));
    }

    seedDefaultCategoriesIfEmpty();

    return _firebaseService.categoriesRef.snapshots().map((snapshot) {
      final list = snapshot.docs.map((doc) {
        return CategoryModel.fromJson(doc.data(), doc.id);
      }).toList();
      _localCache
        ..clear()
        ..addAll(list);
      return list;
    });
  }

  Future<List<CategoryModel>> getCategories() async {
    if (!_firebaseService.isInitialized) return List.of(_localCache);

    final snapshot = await _firebaseService.categoriesRef.get();
    return snapshot.docs.map((doc) {
      return CategoryModel.fromJson(doc.data(), doc.id);
    }).toList();
  }

  Future<String> addCategory(String name) async {
    final trimmed = name.trim();
    final normalized = trimmed.toLowerCase();
    final existing = _firebaseService.isInitialized
        ? await getCategories()
        : List<CategoryModel>.of(_localCache);
    if (existing.any((c) => c.name.trim().toLowerCase() == normalized)) {
      throw const DuplicateCategoryException();
    }

    if (_firebaseService.isInitialized) {
      final docRef = _firebaseService.categoriesRef.doc();
      await docRef.set({'id': docRef.id, 'name': trimmed});
      final newCat = CategoryModel(id: docRef.id, name: trimmed);
      _localCache.removeWhere((c) => c.id == docRef.id);
      _localCache.add(newCat);
      return docRef.id;
    }

    final localId = 'cat_${DateTime.now().millisecondsSinceEpoch}';
    _localCache.add(CategoryModel(id: localId, name: trimmed));
    return localId;
  }

  Future<void> deleteCategory(String id) async {
    if (_firebaseService.isInitialized) {
      await _firebaseService.categoriesRef.doc(id).delete();
    }
    _localCache.removeWhere((c) => c.id == id);
  }
}
