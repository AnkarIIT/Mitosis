// test/chunker_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/src/ingestion/chunker.dart';

void main() {
  group('Chunker', () {
    late Chunker chunker;

    setUp(() {
      chunker = Chunker(targetTokens: 100, overlapTokens: 20, minTokens: 10);
    });

    test('chunks single page with overlap', () {
      // ~200 words ≈ 150 tokens
      final text = 'word ' * 200;
      final chunks = chunker.chunkPage(sourceId: 'src1', page: 1, text: text);

      expect(chunks.length, greaterThan(1));
      expect(chunks.first.page, 1);
      expect(chunks.first.ordinal, 0);
      expect(chunks.last.ordinal, chunks.length - 1);

      // Verify overlap: last words of chunk N ≈ first words of chunk N+1
      final chunk1Words = chunks[0].text.split(' ').take(10).toList();
      final chunk2Words = chunks[1].text.split(' ').take(10).toList();
      expect(chunk1Words.last, chunk2Words.first);
    });

    test('preserves page numbers correctly', () {
      final pageTexts = {
        1: 'page one content ' * 50,
        2: 'page two content ' * 50,
        3: 'page three content ' * 50,
      };
      final chunks = chunker.chunkDocument(sourceId: 'src1', pageTexts: pageTexts);

      final page1Chunks = chunks.where((c) => c.page == 1).toList();
      final page2Chunks = chunks.where((c) => c.page == 2).toList();
      final page3Chunks = chunks.where((c) => c.page == 3).toList();

      expect(page1Chunks, isNotEmpty);
      expect(page2Chunks, isNotEmpty);
      expect(page3Chunks, isNotEmpty);
      expect(page1Chunks.first.id, startsWith('src1:1:'));
      expect(page2Chunks.first.id, startsWith('src1:2:'));
    });

    test('deterministic IDs for same input', () {
      final text = 'deterministic chunking test ' * 30;
      final chunks1 = chunker.chunkPage(sourceId: 'src1', page: 1, text: text);
      final chunks2 = chunker.chunkPage(sourceId: 'src1', page: 1, text: text);

      expect(chunks1.length, chunks2.length);
      for (int i = 0; i < chunks1.length; i++) {
        expect(chunks1[i].id, chunks2[i].id);
        expect(chunks1[i].text, chunks2[i].text);
      }
    });

    test('skips too-short chunks', () {
      final text = 'tiny'; // < minTokens
      final chunks = chunker.chunkPage(sourceId: 'src1', page: 1, text: text);
      expect(chunks, isEmpty);
    });

    test('handles empty page', () {
      final chunks = chunker.chunkPage(sourceId: 'src1', page: 1, text: '');
      expect(chunks, isEmpty);
    });

    test('Hindi text chunking (Devanagari words)', () {
      final hindiText = 'केल्विन चक्र प्रकाश संश्लेषण की एक महत्वपूर्ण प्रक्रिया है ' * 20;
      final chunks = chunker.chunkPage(sourceId: 'src1', page: 1, text: hindiText);

      expect(chunks, isNotEmpty);
      expect(chunks.first.text, contains('केल्विन'));
      expect(chunks.first.text, contains('प्रकाश'));
    });

    test('token count approximation is reasonable', () {
      final text = 'word ' * 100; // ~75 tokens
      final chunks = chunker.chunkPage(sourceId: 'src1', page: 1, text: text);
      
      for (final chunk in chunks) {
        expect(chunk.tokenCount, greaterThan(0));
        expect(chunk.tokenCount, lessThan(200));
      }
    });
  });
}