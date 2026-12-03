// lib/src/search/neet_term_map.dart
// Source: NCERT Class 11/12 Biology/Chemistry/Physics Hindi glossaries
// Word-boundary regex, case-insensitive
// Using Unicode escapes for Devanagari to avoid encoding issues

/// Returns the NEET term map for Hindi/English query expansion
Map<String, String> getNeetTermMap() {
  return <String, String>{
    // Biology
    r'\bcalvin cycle\b': '\u0915\u0947\u0932\u094d\u0935\u093f\u0928 \u091a\u0915\u094d\u0930',
    r'\bkrebs cycle\b': '\u0915\u094d\u0930\u0947\u092c\u094d\u0938 \u091a\u0915\u094d\u0930',
    r'\bphotosynthesis\b':
        '\u092a\u094d\u0930\u0915\u093e\u0936 \u0938\u0902\u0938\u094d\u0915\u093e\u0930\u0923',
    r'\brespiration\b': '\u0936\u094d\u0935\u0938\u0928',
    r'\bmitosis\b':
        '\u0938\u092e\u0938\u0942\u0924\u094d\u0930\u0940 \u0935\u093f\u092d\u093e\u091c\u0928',
    r'\bmeiosis\b':
        '\u0905\u0930\u094d\u0927\u0938\u0942\u0924\u094d\u0930\u0940 \u0935\u093f\u092d\u093e\u091c\u0928',
    r'\bhardy.?weinberg\b':
        '\u0939\u093e\u0930\u094d\u0921\u0940-\u0935\u093e\u092f\u0928\u092c\u0930\u094d\u0917',
    r'\bgenetic drift\b':
        '\u0906\u0928\u0941\u0935\u093e\u0902\u0936\u093f\u0915 \u0935\u093f\u091a\u0932\u0928',
    r'\bnatural selection\b':
        '\u092a\u094d\u0930\u093e\u0915\u0943\u0924\u093f\u0915 \u091a\u092f\u0928',
    r'\btranscription\b': '\u0905\u0928\u0941\u0932\u0947\u0916\u0928',
    r'\btranslation\b': '\u0905\u0928\u0941\u0935\u093e\u0926',
    r'\breplication\b': '\u092a\u094d\u0930\u0924\u093f\u0915\u0943\u0924\u093f',
    r'\bmutation\b': '\u0909\u092a\u094d\u092a\u0930\u093f\u0935\u0930\u094d\u0924\u0928',
    r'\bevolution\b': '\u0935\u093f\u0915\u093e\u0938',
    r'\btaxonomy\b': '\u0935\u0930\u094d\u0917\u093f\u0915\u0930\u0923',
    r'\bphylum\b': '\u092b\u093e\u0908\u0932\u092d',
    r'\bgenus\b': '\u091c\u0940\u0928\u0938',
    r'\bspecies\b': '\u092a\u094d\u0930\u091c\u093e\u0924\u093f',

    // Chemistry
    r'\bph\b': '\u092a\u0940\u090c',
    r'\bmolarity\b': '\u092e\u094b\u0932\u0930\u0924\u093e',
    r'\bnormality\b': '\u0928\u0949\u0930\u094d\u092e\u093e\u0932\u093f\u091f\u0940',
    r'\bmolality\b': '\u092e\u094b\u0932\u0948\u0932\u093f\u091f\u0940',
    r'\ble chatelier\b': '\u0932\u093e \u0936\u0948\u091f\u0947\u0932\u093f\u092f\u0930',
    r'\bequilibrium\b': '\u0938\u093e\u092e\u094d\u092f\u093e\u0935\u0938\u094d\u0925\u093e',
    r'\bpk\b': '\u092a\u0940\u0915\u0947',
    r'\bbuffer\b': '\u092c\u092c\u0930',
    r'\btitration\b': '\u091f\u093e\u0930\u0938\u094d\u091f\u0947\u0936\u0928',
    r'\boxidation\b': '\u0911\u0915\u094d\u0938\u0938\u093e\u092f\u0928',
    r'\breduction\b': '\u0905\u092a\u091a\u092f\u0928',
    r'\belectrochemistry\b':
        '\u0935\u093f\u0926\u094d\u092f\u0941\u0924 \u0930\u0938\u093e\u092f\u0928',
    r'\bgalvanic\b': '\u0917\u094d\u092f\u093e\u0932\u094d\u0935\u0947\u0928\u093f\u0915',
    r'\belectrolysis\b':
        '\u0935\u093f\u0926\u094d\u092f\u0941\u0924 \u0905\u092a\u0918\u093e\u091f\u0928',

    // Physics
    'ohm\'?s law': '\u0913\u092e \u0915\u093e \u0928\u093f\u092f\u092e',
    'newton\'?s law': '\u0928\u094d\u092f\u0942\u091f\u0928 \u0915\u0947 \u0928\u093f\u092f\u092e',
    r'\bthermodynamics\b': '\u090c\u0942\u0937\u094d\u092e\u093e\u0917\u0924\u093f\u0915\u0940',
    r'\bentropy\b': '\u090f\u0928\u094d\u091f\u094d\u0930\u094b\u092a\u0940',
    r'\benhalpy\b':
        '\u090f\u0928\u094d\u091f\u094d\u0939\u094d\u092e\u093e\u0932\u094d\u0938\u0940',
    r'\bkinematics\b': '\u0917\u0924\u093f\u0915\u0940',
    r'\bdynamics\b': '\u092c\u0932\u0917\u0924\u093f\u0915\u0940',
    r'\bwork energy\b': '\u0915\u093e\u0930\u094d\u092f \u090c\u0930\u094d\u091c\u093e',
    r'\bmomentum\b': '\u0938\u0902\u0935\u0947\u0917',
    r'\brotation\b': '\u0918\u0942\u0930\u094d\u0923',
    r'\bgravitation\b':
        '\u0917\u0941\u0930\u0941\u0924\u094d\u0935\u093e\u0915\u0930\u094d\u0937\u0923',
    r'\bwave\b': '\u0924\u0930\u0902\u0917',
    r'\boptics\b':
        '\u092a\u094d\u0930\u0915\u093e\u0936 \u0935\u093f\u091c\u094d\u091e\u093e\u0928',
    r'\belectric field\b':
        '\u0935\u093f\u0926\u094d\u092f\u0941\u0924 \u0915\u094d\u0937\u0947\u0924\u094d\u0930',
    r'\bmagnetic field\b':
        '\u091a\u0941\u0902\u092c\u0915\u0940\u092f \u0915\u094d\u0937\u0947\u0924\u094d\u0930',

    // Common acronyms (word-boundary prevents false matches)
    r'\batp\b': '\u090f\u091f\u093f\u092a\u0940',
    r'\badp\b': '\u090f\u0921\u093f\u092a\u0940',
    r'\bdna\b': '\u0921\u093f\u090f\u0928\u094d\u090e',
    r'\brna\b': '\u090e\u093e\u0928\u094d\u090e',
    r'\bmrna\b': '\u090f\u092e\u090e\u0928\u093e',
    r'\btrna\b': '\u091f\u093f\u090e\u0928\u093e',
    r'\brrna\b': '\u090e\u093e\u0930\u092e\u0928\u093e',
    r'\bnadp\b': '\u090f\u0928\u090e\u0921\u093e\u092a\u0940',
    r'\bnad\b': '\u090f\u0928\u090e\u0921\u093f',
    r'\bfad\b': '\u090f\u0924\u093e\u092c\u093f\u092f\u0941',
    r'\bcoa\b': '\u0915\u094b\u090f\u0928\u094d\u091c\u093e\u092e \u090f',
    r'\bppm\b': '\u092a\u0940\u092e\u0940\u090e\u092e',
    r'\bsi\b': '\u090f\u0938\u0906\u0908',
  };
}

/// Expand query with Hindi/English term mappings for better FTS5 recall
String expandQuery(String query) {
  final termMap = getNeetTermMap();
  var expanded = query;
  for (final entry in termMap.entries) {
    final regex = RegExp(entry.key, caseSensitive: false);
    if (regex.hasMatch(query)) {
      expanded += ' ${entry.value}';
    }
    // Also check if Hindi term present → add English
    if (query.contains(entry.value)) {
      // Extract base English term from regex pattern
      final enTerm = entry.key.replaceAll(r'\b', '').replaceAll(r'\?', '').replaceAll(r"'", '');
      expanded += ' $enTerm';
    }
  }
  return expanded;
}
