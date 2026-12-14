import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_vendor/features/categories/model/categories_repository.dart';
import 'package:cospace_vendor/features/categories/view_model/categories_state.dart';

/// Cubit managing workspace categories business logic and state.
class CategoriesCubit extends Cubit<CategoriesState> {
  final CategoriesRepository _repository;
  StreamSubscription? _categoriesSubscription;

  CategoriesCubit({CategoriesRepository? repository})
      : _repository = repository ?? CategoriesRepository(),
        super(const CategoriesInitial());

  /// Subscribes to the real-time categories stream.
  void listenToCategories() {
    if (!isClosed) emit(const CategoriesLoading());
    _categoriesSubscription?.cancel();
    _categoriesSubscription = _repository.getCategoriesStream().listen(
      (categories) {
        if (isClosed) return;
        emit(CategoriesLoaded(categories));
      },
      onError: (error) {
        if (isClosed) return;
        emit(CategoriesError(error.toString()));
      },
    );
  }

  /// Adds a new workspace category. Rethrows failures so dialogs stay open on error.
  Future<String?> addCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    final current = state;
    if (current is CategoriesLoaded) {
      final normalized = trimmed.toLowerCase();
      if (current.categories
          .any((c) => c.name.trim().toLowerCase() == normalized)) {
        throw const DuplicateCategoryException();
      }
    }
    return await _repository.addCategory(trimmed);
  }

  /// Deletes a workspace category by ID. Rethrows failures without clearing loaded state.
  Future<void> deleteCategory(String id) async {
    await _repository.deleteCategory(id);
  }

  @override
  Future<void> close() {
    _categoriesSubscription?.cancel();
    return super.close();
  }
}
