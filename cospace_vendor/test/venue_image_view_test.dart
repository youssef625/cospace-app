import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cospace_vendor/features/venues/widgets/venue_image_view.dart';

const _samplePngDataUri =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

void main() {
  testWidgets('VenueImageView renders Base64 data URI and placeholder on empty',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: VenueImageView(imageUrl: _samplePngDataUri),
              ),
              SizedBox(
                width: 80,
                height: 80,
                child: VenueImageView(
                  imageUrl: '',
                  placeholder: Text('empty-placeholder'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<MemoryImage>());
    expect(find.text('empty-placeholder'), findsOneWidget);
  });
}
