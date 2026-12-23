library ncert_book_catalog;

import '../models/subject_model.dart';

class NcertBookEntry {
  final String subject;
  final String classLevel;
  final String bookName;
  final String assetPath;
  final int chapterNumber;
  final String chapterTitle;

  const NcertBookEntry({
    required this.subject,
    required this.classLevel,
    required this.bookName,
    required this.assetPath,
    required this.chapterNumber,
    required this.chapterTitle,
  });
}

class NcertBookCatalog {
  static const String _base = 'assets/ncert_books';

  /// App chapter ids (in the Botany part of the Biology split) whose NCERT
  /// chapter belongs to Botany; every other Biology chapter is Zoology.
  /// This is the single source of truth for the Botany/Zoology split —
  /// `content_providers.dart` and the resources screen reuse it instead of
  /// keeping their own copies of the list.
  static const Set<String> botanyChapterIds = {
    // Class 11 Botany (NCERT ch 1,2,3,5,6,8,9,10,11,12,13)
    'bio_ch1',
    'bio_ch2',
    'bio_ch3',
    'bio_ch5',
    'bio_ch6',
    'bio_ch8',
    'bio_ch9',
    'bio_ch10',
    'bio_ch13',
    'bio_ch14',
    'bio_cls11_plant_growth',
    // Class 12 Botany (NCERT ch 1,4,5,8,9,10,11,12,13)
    'bio_ch2_12',
    'bio_ch5_12',
    'bio_ch6_12',
    'bio_ch10_12',
    'bio_ch11_12',
    'bio_ch12_12',
    'bio_ch13_12',
    'bio_ch14_12',
    'bio_ch15_12',
  };

  static bool isBotanyChapterId(String chapterId) =>
      botanyChapterIds.contains(chapterId);

  /// Maps app chapter ids -> bundled PDF for chapters that also have an
  /// extracted-text index in `assets/ncert_text/` (used for grounded AI).
  ///
  /// IMPORTANT: the PDF filenames follow NCERT's *rationalised* numbering
  /// (2023 onwards), while the app chapter ids follow the older numbering.
  /// Chapters that the rationalisation removed have no PDF at all, and later
  /// chapters therefore point at a lower file number than their id: app
  /// chapter 13 (Photosynthesis) is `kebo111.pdf`, because Transport in Plants
  /// (old ch 11) and Mineral Nutrition (old ch 12) no longer exist.
  ///
  /// Chapters not listed here still resolve to their PDF through the name
  /// fallback in [entryFor]; they simply have no extracted-text index yet.
  /// Every entry is checked by `scripts/verify_ncert_mapping.py`, which reads
  /// the real title out of each PDF and fails on a mismatch.
  static const Map<String, String> _appChapterPdf = {
    // ---- Biology Class 11 (rationalised: old ch 11-12 removed) ----
    'bio_ch1': '$_base/biology/Biology_Class_11/kebo101.pdf',
    'bio_ch2': '$_base/biology/Biology_Class_11/kebo102.pdf',
    'bio_ch3': '$_base/biology/Biology_Class_11/kebo103.pdf',
    'bio_ch4': '$_base/biology/Biology_Class_11/kebo104.pdf',
    'bio_ch5': '$_base/biology/Biology_Class_11/kebo105.pdf',
    'bio_ch6': '$_base/biology/Biology_Class_11/kebo106.pdf',
    'bio_ch7': '$_base/biology/Biology_Class_11/kebo107.pdf',
    'bio_ch8': '$_base/biology/Biology_Class_11/kebo108.pdf',
    'bio_ch9': '$_base/biology/Biology_Class_11/kebo109.pdf',
    'bio_ch10': '$_base/biology/Biology_Class_11/kebo110.pdf',
    'bio_ch13': '$_base/biology/Biology_Class_11/kebo111.pdf',
    'bio_ch14': '$_base/biology/Biology_Class_11/kebo112.pdf',
    'bio_ch15': '$_base/biology/Biology_Class_11/kebo115.pdf',
    'bio_ch17': '$_base/biology/Biology_Class_11/kebo117.pdf',
    'bio_ch18': '$_base/biology/Biology_Class_11/kebo118.pdf',
    'bio_ch19': '$_base/biology/Biology_Class_11/kebo119.pdf',
    // ---- Biology Class 12 (rationalised: old ch 1 removed) ----
    'bio_ch2_12': '$_base/biology/Biology_Class_12/lebo101.pdf',
    'bio_ch3_12': '$_base/biology/Biology_Class_12/lebo102.pdf',
    'bio_ch4_12': '$_base/biology/Biology_Class_12/lebo103.pdf',
    'bio_ch5_12': '$_base/biology/Biology_Class_12/lebo104.pdf',
    'bio_ch6_12': '$_base/biology/Biology_Class_12/lebo105.pdf',
    'bio_ch7_12': '$_base/biology/Biology_Class_12/lebo106.pdf',
    'bio_ch8_12': '$_base/biology/Biology_Class_12/lebo107.pdf',
    'bio_ch10_12': '$_base/biology/Biology_Class_12/lebo108.pdf',
    'bio_ch11_12': '$_base/biology/Biology_Class_12/lebo109.pdf',
    'bio_ch12_12': '$_base/biology/Biology_Class_12/lebo110.pdf',
    'bio_ch13_12': '$_base/biology/Biology_Class_12/lebo111.pdf',
    'bio_ch14_12': '$_base/biology/Biology_Class_12/lebo112.pdf',
    'bio_ch15_12': '$_base/biology/Biology_Class_12/lebo113.pdf',
    // ---- Chemistry Class 11 ----
    'chem_ch1': '$_base/chemistry/Chemistry_Class_11_Part_1/kech101.pdf',
    'chem_ch2': '$_base/chemistry/Chemistry_Class_11_Part_1/kech102.pdf',
    // ---- Physics Class 11 (rationalised: Physical World removed) ----
    'phys_ch2': '$_base/physics/Physics_Class_11_Part_1/keph101.pdf',
    'phys_ch3': '$_base/physics/Physics_Class_11_Part_1/keph102.pdf',
  };

  /// The chapter PDFs under `assets/ncert_books/` are part of this project
  /// (and can also be re-downloaded from NCERT by
  /// `NcertBookDownloadService`), so the catalog is exposed by default.
  /// Tests can still turn it off with [setDistributionAuthorizedForTest].
  static bool distributionAuthorized = true;

  /// Test-only override for distribution authorization.
  /// Set to true in tests to enable catalog functionality.
  static void setDistributionAuthorizedForTest(bool authorized) {
    distributionAuthorized = authorized;
  }

  static final List<NcertBookEntry> _entries = _buildEntries();

  /// Chapter key -> entry, for UI surfaces that drive grounded AI or PDF
  /// navigation by chapter key (the chat's NCERT ribbon, citation chips).
  static Map<String, NcertBookEntry> get allByChapterKey {
    if (!distributionAuthorized) return const {};
    final byKey = <String, NcertBookEntry>{};
    for (final entry in _entries) {
      final key = _chapterKeyByAssetPath[entry.assetPath];
      if (key != null) byKey[key] = entry;
    }
    return byKey;
  }

  static final Map<String, String> _chapterKeyByAssetPath = {
    for (final entry in _appChapterPdf.entries) entry.value: entry.key,
  };

  /// All known NCERT book entries in chapter order.
  static List<NcertBookEntry> get allEntries => distributionAuthorized
      ? List.unmodifiable(_entries)
      : const <NcertBookEntry>[];

  /// Find an entry by its chapter key (e.g., 'bio_ch1', 'chem_ch1', 'phys_ch2').
  static NcertBookEntry? entryByChapterKey(String chapterKey) {
    if (!distributionAuthorized) return null;
    final path = _appChapterPdf[chapterKey];
    if (path == null) return null;
    try {
      return _entries.firstWhere((e) => e.assetPath == path);
    } catch (_) {
      return null;
    }
  }

  static String _folderForSubject(String subject) {
    switch (subject) {
      case 'Botany':
      case 'Zoology':
      case 'Biology':
        return 'biology';
      case 'Chemistry':
        return 'chemistry';
      case 'Physics':
        return 'physics';
      default:
        return subject.toLowerCase();
    }
  }

  static List<NcertBookEntry> _buildEntries() {
    final list = <NcertBookEntry>[];

    void add(
      String subject,
      String classLevel,
      String bookName,
      String file,
      int number,
      String title,
    ) {
      list.add(
        NcertBookEntry(
          subject: subject,
          classLevel: classLevel,
          bookName: bookName,
          assetPath: '$_base/${_folderForSubject(subject)}/$bookName/$file',
          chapterNumber: number,
          chapterTitle: title,
        ),
      );
    }

    // ---- Botany / Zoology Class 11 ----
    // Biology is split into its two NEET parts: plant chapters are Botany,
    // animal/human chapters are Zoology (see [botanyChapterIds]).
    add(
      'Botany',
      'Class 11',
      'Biology_Class_11',
      'kebo101.pdf',
      1,
      'The Living World',
    );
    add(
      'Botany',
      'Class 11',
      'Biology_Class_11',
      'kebo102.pdf',
      2,
      'Biological Classification',
    );
    add(
      'Botany',
      'Class 11',
      'Biology_Class_11',
      'kebo103.pdf',
      3,
      'Plant Kingdom',
    );
    add(
      'Zoology',
      'Class 11',
      'Biology_Class_11',
      'kebo104.pdf',
      4,
      'Animal Kingdom',
    );
    add(
      'Botany',
      'Class 11',
      'Biology_Class_11',
      'kebo105.pdf',
      5,
      'Morphology of Flowering Plants',
    );
    add(
      'Botany',
      'Class 11',
      'Biology_Class_11',
      'kebo106.pdf',
      6,
      'Anatomy of Flowering Plants',
    );
    add(
      'Zoology',
      'Class 11',
      'Biology_Class_11',
      'kebo107.pdf',
      7,
      'Structural Organisation in Animals',
    );
    add(
      'Botany',
      'Class 11',
      'Biology_Class_11',
      'kebo108.pdf',
      8,
      'Cell: The Unit of Life',
    );
    add(
      'Botany',
      'Class 11',
      'Biology_Class_11',
      'kebo109.pdf',
      9,
      'Biomolecules',
    );
    add(
      'Botany',
      'Class 11',
      'Biology_Class_11',
      'kebo110.pdf',
      10,
      'Cell Cycle and Cell Division',
    );
    add(
      'Botany',
      'Class 11',
      'Biology_Class_11',
      'kebo111.pdf',
      11,
      'Photosynthesis in Higher Plants',
    );
    add(
      'Botany',
      'Class 11',
      'Biology_Class_11',
      'kebo112.pdf',
      12,
      'Respiration in Plants',
    );
    add(
      'Botany',
      'Class 11',
      'Biology_Class_11',
      'kebo113.pdf',
      13,
      'Plant Growth and Development',
    );
    add(
      'Zoology',
      'Class 11',
      'Biology_Class_11',
      'kebo114.pdf',
      14,
      'Breathing and Exchange of Gases',
    );
    add(
      'Zoology',
      'Class 11',
      'Biology_Class_11',
      'kebo115.pdf',
      15,
      'Body Fluids and Circulation',
    );
    add(
      'Zoology',
      'Class 11',
      'Biology_Class_11',
      'kebo116.pdf',
      16,
      'Excretory Products and their Elimination',
    );
    add(
      'Zoology',
      'Class 11',
      'Biology_Class_11',
      'kebo117.pdf',
      17,
      'Locomotion and Movement',
    );
    add(
      'Zoology',
      'Class 11',
      'Biology_Class_11',
      'kebo118.pdf',
      18,
      'Neural Control and Coordination',
    );
    add(
      'Zoology',
      'Class 11',
      'Biology_Class_11',
      'kebo119.pdf',
      19,
      'Chemical Coordination and Integration',
    );

    // ---- Botany / Zoology Class 12 ----
    // Numbers/titles reflect the rationalised edition, i.e. what is actually
    // inside lebo101..lebo113 (see _appChapterPdf for the id -> file mapping).
    add(
      'Botany',
      'Class 12',
      'Biology_Class_12',
      'lebo101.pdf',
      1,
      'Sexual Reproduction in Flowering Plants',
    );
    add(
      'Zoology',
      'Class 12',
      'Biology_Class_12',
      'lebo102.pdf',
      2,
      'Human Reproduction',
    );
    add(
      'Zoology',
      'Class 12',
      'Biology_Class_12',
      'lebo103.pdf',
      3,
      'Reproductive Health',
    );
    add(
      'Botany',
      'Class 12',
      'Biology_Class_12',
      'lebo104.pdf',
      4,
      'Principles of Inheritance and Variation',
    );
    add(
      'Botany',
      'Class 12',
      'Biology_Class_12',
      'lebo105.pdf',
      5,
      'Molecular Basis of Inheritance',
    );
    add(
      'Zoology',
      'Class 12',
      'Biology_Class_12',
      'lebo106.pdf',
      6,
      'Evolution',
    );
    add(
      'Zoology',
      'Class 12',
      'Biology_Class_12',
      'lebo107.pdf',
      7,
      'Human Health and Disease',
    );
    add(
      'Botany',
      'Class 12',
      'Biology_Class_12',
      'lebo108.pdf',
      8,
      'Microbes in Human Welfare',
    );
    add(
      'Botany',
      'Class 12',
      'Biology_Class_12',
      'lebo109.pdf',
      9,
      'Biotechnology: Principles and Processes',
    );
    add(
      'Botany',
      'Class 12',
      'Biology_Class_12',
      'lebo110.pdf',
      10,
      'Biotechnology and its Applications',
    );
    add(
      'Botany',
      'Class 12',
      'Biology_Class_12',
      'lebo111.pdf',
      11,
      'Organisms and Populations',
    );
    add(
      'Botany',
      'Class 12',
      'Biology_Class_12',
      'lebo112.pdf',
      12,
      'Ecosystem',
    );
    add(
      'Botany',
      'Class 12',
      'Biology_Class_12',
      'lebo113.pdf',
      13,
      'Biodiversity and Conservation',
    );

    // ---- Chemistry Class 11 ----
    // Rationalised edition: Part 1 has Units 1-6, Part 2 Units 7-9.
    // (States of Matter, Hydrogen and the s-/p-Block units were removed.)
    add(
      'Chemistry',
      'Class 11',
      'Chemistry_Class_11_Part_1',
      'kech101.pdf',
      1,
      'Some Basic Concepts of Chemistry',
    );
    add(
      'Chemistry',
      'Class 11',
      'Chemistry_Class_11_Part_1',
      'kech102.pdf',
      2,
      'Structure of Atom',
    );
    add(
      'Chemistry',
      'Class 11',
      'Chemistry_Class_11_Part_1',
      'kech103.pdf',
      3,
      'Classification of Elements and Periodicity in Properties',
    );
    add(
      'Chemistry',
      'Class 11',
      'Chemistry_Class_11_Part_1',
      'kech104.pdf',
      4,
      'Chemical Bonding and Molecular Structure',
    );
    add(
      'Chemistry',
      'Class 11',
      'Chemistry_Class_11_Part_1',
      'kech105.pdf',
      5,
      'Thermodynamics',
    );
    add(
      'Chemistry',
      'Class 11',
      'Chemistry_Class_11_Part_1',
      'kech106.pdf',
      6,
      'Equilibrium',
    );
    add(
      'Chemistry',
      'Class 11',
      'Chemistry_Class_11_Part_2',
      'kech201.pdf',
      7,
      'Redox Reactions',
    );
    add(
      'Chemistry',
      'Class 11',
      'Chemistry_Class_11_Part_2',
      'kech202.pdf',
      8,
      'Organic Chemistry: Some Basic Principles and Techniques',
    );
    add(
      'Chemistry',
      'Class 11',
      'Chemistry_Class_11_Part_2',
      'kech203.pdf',
      9,
      'Hydrocarbons',
    );

    // ---- Chemistry Class 12 ----
    // Rationalised edition: Units 1-5 in Part 1, Units 6-10 in Part 2.
    // (The Solid State, Surface Chemistry, p-Block, Polymers and Chemistry
    // in Everyday Life units were removed.)
    add(
      'Chemistry',
      'Class 12',
      'Chemistry_Class_12_Part_1',
      'lech101.pdf',
      1,
      'Solutions',
    );
    add(
      'Chemistry',
      'Class 12',
      'Chemistry_Class_12_Part_1',
      'lech102.pdf',
      2,
      'Electrochemistry',
    );
    add(
      'Chemistry',
      'Class 12',
      'Chemistry_Class_12_Part_1',
      'lech103.pdf',
      3,
      'Chemical Kinetics',
    );
    add(
      'Chemistry',
      'Class 12',
      'Chemistry_Class_12_Part_1',
      'lech104.pdf',
      4,
      'The d- and f-Block Elements',
    );
    add(
      'Chemistry',
      'Class 12',
      'Chemistry_Class_12_Part_1',
      'lech105.pdf',
      5,
      'Coordination Compounds',
    );
    add(
      'Chemistry',
      'Class 12',
      'Chemistry_Class_12_Part_2',
      'lech201.pdf',
      6,
      'Haloalkanes and Haloarenes',
    );
    add(
      'Chemistry',
      'Class 12',
      'Chemistry_Class_12_Part_2',
      'lech202.pdf',
      7,
      'Alcohols, Phenols and Ethers',
    );
    add(
      'Chemistry',
      'Class 12',
      'Chemistry_Class_12_Part_2',
      'lech203.pdf',
      8,
      'Aldehydes, Ketones and Carboxylic Acids',
    );
    add(
      'Chemistry',
      'Class 12',
      'Chemistry_Class_12_Part_2',
      'lech204.pdf',
      9,
      'Amines',
    );
    add(
      'Chemistry',
      'Class 12',
      'Chemistry_Class_12_Part_2',
      'lech205.pdf',
      10,
      'Biomolecules',
    );

    // ---- Physics Class 11 ----
    // Rationalised edition: "Physical World" was removed, so keph101 is
    // chapter 1 (Units and Measurements) and keph107 is Gravitation.
    // Chapters 8-14 are in Part 2 (keph201..keph207).
    add(
      'Physics',
      'Class 11',
      'Physics_Class_11_Part_1',
      'keph101.pdf',
      1,
      'Units and Measurements',
    );
    add(
      'Physics',
      'Class 11',
      'Physics_Class_11_Part_1',
      'keph102.pdf',
      2,
      'Motion in a Straight Line',
    );
    add(
      'Physics',
      'Class 11',
      'Physics_Class_11_Part_1',
      'keph103.pdf',
      3,
      'Motion in a Plane',
    );
    add(
      'Physics',
      'Class 11',
      'Physics_Class_11_Part_1',
      'keph104.pdf',
      4,
      'Laws of Motion',
    );
    add(
      'Physics',
      'Class 11',
      'Physics_Class_11_Part_1',
      'keph105.pdf',
      5,
      'Work, Energy and Power',
    );
    add(
      'Physics',
      'Class 11',
      'Physics_Class_11_Part_1',
      'keph106.pdf',
      6,
      'Systems of Particles and Rotational Motion',
    );
    add(
      'Physics',
      'Class 11',
      'Physics_Class_11_Part_1',
      'keph107.pdf',
      7,
      'Gravitation',
    );
    add(
      'Physics',
      'Class 11',
      'Physics_Class_11_Part_2',
      'keph201.pdf',
      8,
      'Mechanical Properties of Solids',
    );
    add(
      'Physics',
      'Class 11',
      'Physics_Class_11_Part_2',
      'keph202.pdf',
      9,
      'Mechanical Properties of Fluids',
    );
    add(
      'Physics',
      'Class 11',
      'Physics_Class_11_Part_2',
      'keph203.pdf',
      10,
      'Thermal Properties of Matter',
    );
    add(
      'Physics',
      'Class 11',
      'Physics_Class_11_Part_2',
      'keph204.pdf',
      11,
      'Thermodynamics',
    );
    add(
      'Physics',
      'Class 11',
      'Physics_Class_11_Part_2',
      'keph205.pdf',
      12,
      'Kinetic Theory',
    );
    add(
      'Physics',
      'Class 11',
      'Physics_Class_11_Part_2',
      'keph206.pdf',
      13,
      'Oscillations',
    );
    add(
      'Physics',
      'Class 11',
      'Physics_Class_11_Part_2',
      'keph207.pdf',
      14,
      'Waves',
    );

    // ---- Physics Class 12 ----
    // Part 1 has chapters 1-8 (leph101..leph108), Part 2 chapters 9-14
    // (leph201..leph206, ending with Semiconductor Electronics).
    add(
      'Physics',
      'Class 12',
      'Physics_Class_12_Part_1',
      'leph101.pdf',
      1,
      'Electric Charges and Fields',
    );
    add(
      'Physics',
      'Class 12',
      'Physics_Class_12_Part_1',
      'leph102.pdf',
      2,
      'Electrostatic Potential and Capacitance',
    );
    add(
      'Physics',
      'Class 12',
      'Physics_Class_12_Part_1',
      'leph103.pdf',
      3,
      'Current Electricity',
    );
    add(
      'Physics',
      'Class 12',
      'Physics_Class_12_Part_1',
      'leph104.pdf',
      4,
      'Moving Charges and Magnetism',
    );
    add(
      'Physics',
      'Class 12',
      'Physics_Class_12_Part_1',
      'leph105.pdf',
      5,
      'Magnetism and Matter',
    );
    add(
      'Physics',
      'Class 12',
      'Physics_Class_12_Part_1',
      'leph106.pdf',
      6,
      'Electromagnetic Induction',
    );
    add(
      'Physics',
      'Class 12',
      'Physics_Class_12_Part_1',
      'leph107.pdf',
      7,
      'Alternating Current',
    );
    add(
      'Physics',
      'Class 12',
      'Physics_Class_12_Part_1',
      'leph108.pdf',
      8,
      'Electromagnetic Waves',
    );
    add(
      'Physics',
      'Class 12',
      'Physics_Class_12_Part_2',
      'leph201.pdf',
      9,
      'Ray Optics and Optical Instruments',
    );
    add(
      'Physics',
      'Class 12',
      'Physics_Class_12_Part_2',
      'leph202.pdf',
      10,
      'Wave Optics',
    );
    add(
      'Physics',
      'Class 12',
      'Physics_Class_12_Part_2',
      'leph203.pdf',
      11,
      'Dual Nature of Radiation and Matter',
    );
    add(
      'Physics',
      'Class 12',
      'Physics_Class_12_Part_2',
      'leph204.pdf',
      12,
      'Atoms',
    );
    add(
      'Physics',
      'Class 12',
      'Physics_Class_12_Part_2',
      'leph205.pdf',
      13,
      'Nuclei',
    );
    add(
      'Physics',
      'Class 12',
      'Physics_Class_12_Part_2',
      'leph206.pdf',
      14,
      'Semiconductor Electronics',
    );

    return list;
  }

  /// Resolves the official NCERT PDF for an app chapter.
  ///
  /// Returns null for chapters the rationalised syllabus removed: the name
  /// fallback below would otherwise happily match a same-titled chapter from a
  /// different book and serve the wrong PDF.
  static NcertBookEntry? entryFor(Chapter chapter) {
    if (!distributionAuthorized) return null;
    if (chapter.isRemovedFromSyllabus) return null;
    final direct = _appChapterPdf[chapter.id];
    if (direct != null) {
      return _entries.where((e) => e.assetPath == direct).firstOrNull;
    }
    return _matchByName(chapter);
  }

  static bool isAvailable(Chapter chapter) => entryFor(chapter) != null;

  /// All chapters belonging to the same subject part and class as [entry],
  /// in NCERT chapter order (used for the in-reader chapter sidebar).
  ///
  /// For Botany/Zoology entries this is only that part's chapters; for
  /// Chemistry/Physics it spans Part 1 + Part 2 of the class in order.
  static List<NcertBookEntry> chaptersOfBook(NcertBookEntry entry) {
    final chapters = _entries
        .where(
          (e) => e.subject == entry.subject && e.classLevel == entry.classLevel,
        )
        .toList();
    chapters.sort((a, b) => a.chapterNumber.compareTo(b.chapterNumber));
    return chapters;
  }

  static NcertBookEntry? _matchByName(Chapter chapter) {
    final appName = _normalize(chapter.name);
    if (appName.length < 5) return null;
    final acceptedSubjects = _entrySubjectsFor(chapter.subjectId);
    final entries = _entries
        .where(
          (e) =>
              acceptedSubjects.contains(e.subject) &&
              e.classLevel == chapter.classLevel,
        )
        .toList();
    for (final e in entries) {
      final title = _normalize(e.chapterTitle);
      if (appName == title ||
          title.contains(appName) ||
          appName.contains(title)) {
        return e;
      }
    }
    // Token fallback for shortened app titles, e.g. "Aldehydes, Ketones &
    // Acids" -> "Aldehydes, Ketones and Carboxylic Acids", or
    // "System of Particles & Rotation" -> "Systems of Particles and
    // Rotational Motion" (simple prefix stems count as the same token).
    final appTokens = _significantTokens(appName);
    if (appTokens.isEmpty) return null;
    for (final e in entries) {
      final titleTokens = _significantTokens(_normalize(e.chapterTitle));
      if (appTokens.every(
        (token) =>
            titleTokens.any((titleToken) => _tokenMatches(token, titleToken)),
      )) {
        return e;
      }
    }
    return null;
  }

  static Set<String> _significantTokens(String normalized) => normalized
      .split(' ')
      .where(
        (token) =>
            (token.length > 2 || RegExp(r'\d').hasMatch(token)) &&
            token != 'and' &&
            token != 'the',
      )
      .toSet();

  static bool _tokenMatches(String a, String b) {
    if (a == b) return true;
    final shorter = a.length < b.length ? a : b;
    final longer = a.length < b.length ? b : a;
    return shorter.length >= 4 && longer.startsWith(shorter);
  }

  /// Catalog subjects an app chapter may match, by its subject id.
  /// Legacy 'bio'/'general_bio' chapters may match either Botany or Zoology.
  static Set<String> _entrySubjectsFor(String subjectId) {
    switch (subjectId) {
      case 'botany':
        return const {'Botany'};
      case 'zoology':
        return const {'Zoology'};
      case 'bio':
      case 'general_bio':
        return const {'Botany', 'Zoology'};
      case 'chem':
        return const {'Chemistry'};
      case 'phys':
        return const {'Physics'};
      default:
        return {subjectNameFor(subjectId)};
    }
  }

  static String subjectNameFor(String subjectId) {
    switch (subjectId) {
      case 'botany':
        return 'Botany';
      case 'zoology':
        return 'Zoology';
      case 'bio':
      case 'general_bio':
        return 'Biology';
      case 'chem':
        return 'Chemistry';
      case 'phys':
        return 'Physics';
      default:
        return subjectId;
    }
  }

  static String _normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll('&', 'and')
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
