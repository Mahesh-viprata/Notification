import 'package:finroute_collect/features/tour/domain/tour_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GuidedTourCatalog', () {
    test(
      'defines all 8 bilingual chapters with non-empty EN and Telugu copy',
      () {
        expect(GuidedTourCatalog.chapters.length, 8);
        final ids = <String>{};

        for (final ch in GuidedTourCatalog.chapters) {
          expect(ids.add(ch.id), isTrue, reason: 'Duplicate chapter ${ch.id}');
          expect(ch.minutes, greaterThan(0));
          expect(ch.titleEn.trim(), isNotEmpty);
          expect(ch.titleTe.trim(), isNotEmpty);
          expect(ch.steps, isNotEmpty);

          for (final step in ch.steps) {
            expect(step.titleEn.trim(), isNotEmpty);
            expect(step.titleTe.trim(), isNotEmpty);
            expect(step.bodyEn.trim(), isNotEmpty);
            expect(step.bodyTe.trim(), isNotEmpty);
          }
        }
      },
    );
  });
}
