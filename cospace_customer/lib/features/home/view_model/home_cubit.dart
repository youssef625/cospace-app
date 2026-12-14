import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_customer/features/home/model/category_model.dart';
import 'package:cospace_customer/features/home/model/home_repository.dart';
import 'package:cospace_customer/features/home/model/venue_model.dart';
import 'package:cospace_customer/features/home/view_model/home_state.dart';

/// Cubit managing home screen state: categories and venues.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({HomeRepository? homeRepository})
      : _homeRepository = homeRepository ?? HomeRepository(),
        super(const HomeInitial());

  final HomeRepository _homeRepository;
  StreamSubscription<List<CategoryModel>>? _categoriesSub;
  StreamSubscription<List<VenueModel>>? _venuesSub;

  List<CategoryModel> _allCategories = [];
  List<VenueModel> _allVenues = [];
  bool _categoriesReady = false;
  bool _venuesReady = false;
  String? _selectedCategoryId;
  String _searchQuery = '';

  Future<void> loadCategories() async {
    await _categoriesSub?.cancel();
    await _venuesSub?.cancel();
    _categoriesReady = false;
    _venuesReady = false;
    _selectedCategoryId = null;
    _searchQuery = '';

    if (!isClosed) emit(const HomeLoading());

    _categoriesSub = _homeRepository.watchCategories().listen(
      (categories) {
        _allCategories = categories;
        _categoriesReady = true;
        _emitFiltered();
      },
      onError: (Object error) {
        if (!isClosed) emit(HomeError(error.toString()));
      },
    );

    _venuesSub = _homeRepository.watchVenues().listen(
      (venues) {
        _allVenues = venues;
        _venuesReady = true;
        _emitFiltered();
      },
      onError: (Object error) {
        if (!isClosed) emit(HomeError(error.toString()));
      },
    );
  }

  void _emitFiltered() {
    if (!_categoriesReady || !_venuesReady || isClosed) return;

    if (_allCategories.isEmpty ||
        (_selectedCategoryId != null &&
            !_allCategories.any((c) => c.id == _selectedCategoryId))) {
      _selectedCategoryId = null;
    }

    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final List<VenueModel> filtered;
    if (normalizedQuery.isNotEmpty) {
      filtered = _allVenues
          .where((v) => v.name.toLowerCase().contains(normalizedQuery))
          .toList();
    } else if (_selectedCategoryId != null) {
      filtered = _allVenues
          .where((v) => v.categoryId == _selectedCategoryId)
          .toList();
    } else {
      filtered = List<VenueModel>.from(_allVenues);
    }

    emit(HomeLoaded(
      categories: List<CategoryModel>.unmodifiable(_allCategories),
      venues: filtered,
      selectedCategoryId: _selectedCategoryId,
      searchQuery: _searchQuery,
    ));
  }

  Future<void> selectCategory(String? categoryId) async {
    if (state is! HomeLoaded) return;
    _selectedCategoryId = categoryId;
    _searchQuery = '';
    _emitFiltered();
  }

  Future<void> searchVenuesByName(String query) async {
    if (state is! HomeLoaded) return;
    _searchQuery = query.trim();
    if (_searchQuery.isNotEmpty) {
      _selectedCategoryId = null;
    }
    _emitFiltered();
  }

  /// Clears cached filters, categories, venues, and stream subscriptions.
  Future<void> reset() async {
    await _categoriesSub?.cancel();
    await _venuesSub?.cancel();
    _categoriesSub = null;
    _venuesSub = null;
    _allCategories = [];
    _allVenues = [];
    _categoriesReady = false;
    _venuesReady = false;
    _selectedCategoryId = null;
    _searchQuery = '';
    if (!isClosed) emit(const HomeInitial());
  }

  @override
  Future<void> close() async {
    await _categoriesSub?.cancel();
    await _venuesSub?.cancel();
    return super.close();
  }
}
