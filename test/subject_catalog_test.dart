import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/core/providers/providers.dart'
    show subjectByIdProvider, subjectCatalogByBatchProvider;

void main() {
  group('batch-aware subject catalog', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());

    test(
      'splits Biology into Botany and Zoology and includes missing plant chapters',
      () {
        final subjects = container.read(
          subjectCatalogByBatchProvider('Dropper'),
        );
        expect(subjects.map((subject) => subject.id), [
          'botany',
          'zoology',
          'general_bio',
          'chem',
          'phys',
        ]);
        expect(subjects.first.name, 'Botany');
        expect(subjects[1].name, 'Zoology');
        expect(
          subjects.first.chapters.any(
            (chapter) => chapter.name == 'Plant Growth and Development',
          ),
          isTrue,
        );
        expect(
          subjects.first.chapters.any(
            (chapter) => chapter.name == 'Microbes in Human Welfare',
          ),
          isTrue,
        );
        expect(
          subjects[2].chapters.length,
          subjects[0].chapters.length + subjects[1].chapters.length,
        );
        expect(
          subjects[1].chapters.any(
            (chapter) => chapter.name == 'Animal Kingdom',
          ),
          isTrue,
        );
      },
    );

    test('Class 11 and Class 12 catalogs never leak the other class', () {
      for (final batch in ['Class 11', 'Class 12']) {
        final subjects = container.read(subjectCatalogByBatchProvider(batch));
        expect(subjects, hasLength(5));
        for (final subject in subjects) {
          expect(
            subject.chapters,
            isNotEmpty,
            reason: '${subject.name} missing $batch chapters',
          );
          expect(
            subject.chapters.every((chapter) => chapter.classLevel == batch),
            isTrue,
            reason: '${subject.name} contains chapters outside $batch',
          );
        }
      }
    });

    test('legacy Biology route resolves the complete Biology aggregate', () {
      final biology = container.read(subjectByIdProvider('bio'))!;
      expect(biology.id, 'general_bio');
      expect(
        biology.chapters.any(
          (chapter) => chapter.name == 'Plant Growth and Development',
        ),
        isTrue,
      );
    });

    test(
      'Dropper receives both classes and complete Physics/Chemistry indexes',
      () {
        final subjects = container.read(
          subjectCatalogByBatchProvider('Dropper'),
        );
        for (final id in ['phys', 'chem']) {
          final subject = subjects.firstWhere((item) => item.id == id);
          expect(
            subject.chapters.any((chapter) => chapter.classLevel == 'Class 11'),
            isTrue,
          );
          expect(
            subject.chapters.any((chapter) => chapter.classLevel == 'Class 12'),
            isTrue,
          );
        }
        // Updated counts: Physics 29 (phys_ch1 through phys_ch29), Chemistry 30 (chem_ch1 through chem_ch30)
        expect(
          subjects.firstWhere((item) => item.id == 'phys').chapters.length,
          29,
        );
        expect(
          subjects.firstWhere((item) => item.id == 'chem').chapters.length,
          30,
        );
      },
    );
  });
}
