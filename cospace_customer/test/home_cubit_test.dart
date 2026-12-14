import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cospace_customer/features/home/model/category_model.dart';
import 'package:cospace_customer/features/home/model/home_repository.dart';
import 'package:cospace_customer/features/home/model/venue_model.dart';
import 'package:cospace_customer/features/home/view_model/home_cubit.dart';
import 'package:cospace_customer/features/home/view_model/home_state.dart';
import 'package:cospace_customer/features/home/widgets/venue_image.dart';
import 'package:cospace_customer/features/home/widgets/venue_search_bar.dart';
import 'package:cospace_customer/l10n/app_localizations.dart';

class _FakeHomeRepository extends HomeRepository {
  final categoriesController =
      StreamController<List<CategoryModel>>.broadcast();
  final venuesController = StreamController<List<VenueModel>>.broadcast();

  @override
  Stream<List<CategoryModel>> watchCategories() => categoriesController.stream;

  @override
  Stream<List<VenueModel>> watchVenues() => venuesController.stream;

  Future<void> dispose() async {
    await categoriesController.close();
    await venuesController.close();
  }
}

const _samplePngDataUri =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

void main() {
  const cat1 = CategoryModel(id: 'cat_1', name: 'Study Rooms');
  const cat2 = CategoryModel(id: 'cat_2', name: 'Podcast Studios');

  const venue1 = VenueModel(
    id: 'v_1',
    name: 'Focus Hub',
    description: 'Quiet desk',
    categoryId: 'cat_1',
    imageUrl: _samplePngDataUri,
    roomsCount: 3,
    lat: 30.0,
    lng: 31.0,
  );
  const venue2 = VenueModel(
    id: 'v_2',
    name: 'Sound Wave',
    description: 'Mic booth',
    categoryId: 'cat_2',
    imageUrl: '',
    roomsCount: 2,
    lat: 30.1,
    lng: 31.1,
  );
  const venue3 = VenueModel(
    id: 'v_3',
    name: 'New Study Space',
    description: 'Added live',
    categoryId: 'cat_1',
    imageUrl: '',
    roomsCount: 4,
    lat: 30.2,
    lng: 31.2,
  );

  group('HomeCubit real-time streams', () {
    late _FakeHomeRepository repository;
    late HomeCubit cubit;

    setUp(() {
      repository = _FakeHomeRepository();
      cubit = HomeCubit(homeRepository: repository);
    });

    tearDown(() async {
      await cubit.close();
      await repository.dispose();
    });

    test('emits HomeLoaded with All selected initially and updates live on new venue',
        () async {
      await cubit.loadCategories();
      expect(cubit.state, isA<HomeLoading>());

      repository.categoriesController.add([cat1, cat2]);
      await Future<void>.delayed(Duration.zero);
      // Still waiting for venues stream before emitting HomeLoaded
      expect(cubit.state, isA<HomeLoading>());

      repository.venuesController.add([venue1, venue2]);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, isA<HomeLoaded>());
      var loaded = cubit.state as HomeLoaded;
      expect(loaded.selectedCategoryId, isNull);
      expect(loaded.venues, [venue1, venue2]);

      // Vendor adds venue3 -> customer stream emits automatically
      repository.venuesController.add([venue1, venue2, venue3]);
      await Future<void>.delayed(Duration.zero);

      loaded = cubit.state as HomeLoaded;
      expect(loaded.venues, [venue1, venue2, venue3]);
    });

    test('selectCategory, All (null), and searchVenuesByName filter live venues',
        () async {
      await cubit.loadCategories();
      repository.categoriesController.add([cat1, cat2]);
      repository.venuesController.add([venue1, venue2, venue3]);
      await Future<void>.delayed(Duration.zero);

      await cubit.selectCategory('cat_2');
      var loaded = cubit.state as HomeLoaded;
      expect(loaded.selectedCategoryId, 'cat_2');
      expect(loaded.venues, [venue2]);
      expect(loaded.searchQuery, '');

      // Search across all categories and reset category chip to All (null)
      await cubit.searchVenuesByName('focus');
      loaded = cubit.state as HomeLoaded;
      expect(loaded.searchQuery, 'focus');
      expect(loaded.selectedCategoryId, isNull);
      expect(loaded.venues, [venue1]);

      // Clearing search shows all venues cleanly since category was reset to All
      await cubit.searchVenuesByName('');
      loaded = cubit.state as HomeLoaded;
      expect(loaded.searchQuery, '');
      expect(loaded.selectedCategoryId, isNull);
      expect(loaded.venues, [venue1, venue2, venue3]);

      // Selecting a category clears searchQuery and filters by category
      await cubit.searchVenuesByName('focus');
      await cubit.selectCategory('cat_2');
      loaded = cubit.state as HomeLoaded;
      expect(loaded.selectedCategoryId, 'cat_2');
      expect(loaded.searchQuery, '');
      expect(loaded.venues, [venue2]);

      // Selecting All (null) shows all venues again
      await cubit.selectCategory(null);
      loaded = cubit.state as HomeLoaded;
      expect(loaded.selectedCategoryId, isNull);
      expect(loaded.venues, [venue1, venue2, venue3]);
    });

    test('falls back to All (null) when selected category is deleted live',
        () async {
      await cubit.loadCategories();
      repository.categoriesController.add([cat1, cat2]);
      repository.venuesController.add([venue1, venue2]);
      await Future<void>.delayed(Duration.zero);

      await cubit.selectCategory('cat_1');
      expect((cubit.state as HomeLoaded).selectedCategoryId, 'cat_1');

      repository.categoriesController.add([cat2]);
      await Future<void>.delayed(Duration.zero);

      final loaded = cubit.state as HomeLoaded;
      expect(loaded.selectedCategoryId, isNull);
      expect(loaded.venues, [venue1, venue2]);
    });

    test('loadCategories and reset clear searchQuery and selectedCategoryId',
        () async {
      await cubit.loadCategories();
      repository.categoriesController.add([cat1, cat2]);
      repository.venuesController.add([venue1, venue2, venue3]);
      await Future<void>.delayed(Duration.zero);

      await cubit.selectCategory('cat_1');
      var loaded = cubit.state as HomeLoaded;
      expect(loaded.selectedCategoryId, 'cat_1');

      await cubit.searchVenuesByName('Focus');
      loaded = cubit.state as HomeLoaded;
      expect(loaded.selectedCategoryId, isNull);
      expect(loaded.searchQuery, 'Focus');
      expect(loaded.venues, [venue1]);

      // Reset clears filters and emits HomeInitial
      await cubit.reset();
      expect(cubit.state, isA<HomeInitial>());

      // Next session loadCategories starts with empty query & null category
      await cubit.loadCategories();
      repository.categoriesController.add([cat1, cat2]);
      repository.venuesController.add([venue1, venue2, venue3]);
      await Future<void>.delayed(Duration.zero);

      loaded = cubit.state as HomeLoaded;
      expect(loaded.selectedCategoryId, isNull);
      expect(loaded.searchQuery, '');
      expect(loaded.venues, [venue1, venue2, venue3]);
    });
  });

  group('VenueImage', () {
    testWidgets('renders Base64 data URI as MemoryImage and invalid string as placeholder',
        (tester) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => const MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  VenueImage(imageUrl: _samplePngDataUri, width: 80, height: 80),
                  VenueImage(imageUrl: '/tmp/nonexistent.jpg', width: 80, height: 80),
                ],
              ),
            ),
          ),
        ),
      );

      final images = tester.widgetList<Image>(find.byType(Image)).toList();
      expect(images.length, 1);
      expect(images.first.image, isA<MemoryImage>());
      expect(find.byType(Icon), findsOneWidget);
    });
  });

  group('VenueSearchBar sync', () {
    testWidgets('clears visible TextField text when query prop resets to empty',
        (tester) async {
      String query = 'youssef';
      late StateSetter outerSetState;

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(393, 852),
          enableScaleWH: () => false,
          enableScaleText: () => false,
          builder: (_, _) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: StatefulBuilder(
              builder: (context, setState) {
                outerSetState = setState;
                return Scaffold(
                  body: VenueSearchBar(
                    query: query,
                    onSearch: (val) => query = val,
                  ),
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('youssef'), findsOneWidget);

      outerSetState(() => query = '');
      await tester.pump();

      expect(find.text('youssef'), findsNothing);
    });
  });
}
