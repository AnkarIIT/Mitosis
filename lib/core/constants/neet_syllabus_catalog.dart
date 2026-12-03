import '../models/subject_model.dart' as model;

/// Class-wise chapter index for the syllabus browser. Titles follow the
/// rationalised NCERT chapter catalog already bundled by this app.
class SyllabusChapterDefinition {
  const SyllabusChapterDefinition(
    this.id,
    this.name,
    this.subjectId,
    this.classLevel,
  );

  final String id;
  final String name;
  final String subjectId;
  final String classLevel;

  model.Chapter toChapter() => model.Chapter(
    id: id,
    name: name,
    subjectId: subjectId,
    classLevel: classLevel,
    topics: const [],
  );
}

const syllabusOnlyChapters = <SyllabusChapterDefinition>[
  // Biology chapters missing from the legacy content tree.
  SyllabusChapterDefinition(
    'bio_cls11_plant_growth',
    'Plant Growth and Development',
    'bio',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'bio_cls11_breathing',
    'Breathing and Exchange of Gases',
    'bio',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'bio_cls11_excretion',
    'Excretory Products and their Elimination',
    'bio',
    'Class 11',
  ),

  // Physics — Class 11 (NCERT rationalised chapters).
  SyllabusChapterDefinition(
    'phys_cls11_units',
    'Units & Measurements',
    'phys',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'phys_cls11_plane',
    'Motion in a Plane',
    'phys',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'phys_cls11_laws',
    'Laws of Motion',
    'phys',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'phys_cls11_work',
    'Work, Energy & Power',
    'phys',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'phys_cls11_rotation',
    'System of Particles & Rotation',
    'phys',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'phys_cls11_gravity',
    'Gravitation',
    'phys',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'phys_cls11_solids',
    'Mechanical Properties of Solids',
    'phys',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'phys_cls11_fluids',
    'Mechanical Properties of Fluids',
    'phys',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'phys_cls11_thermal',
    'Thermal Properties of Matter',
    'phys',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'phys_cls11_thermodynamics',
    'Thermodynamics',
    'phys',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'phys_cls11_kinetic',
    'Kinetic Theory',
    'phys',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'phys_cls11_oscillations',
    'Oscillations',
    'phys',
    'Class 11',
  ),
  SyllabusChapterDefinition('phys_cls11_waves', 'Waves', 'phys', 'Class 11'),

  // Physics — Class 12. Semiconductor Electronics is retained as a NEET unit
  // although it is not present in the current rationalised NCERT chapter PDF set.
  SyllabusChapterDefinition(
    'phys_cls12_fields',
    'Electric Charges & Fields',
    'phys',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'phys_cls12_potential',
    'Electrostatic Potential & Capacitance',
    'phys',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'phys_cls12_current',
    'Current Electricity',
    'phys',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'phys_cls12_moving_charges',
    'Moving Charges & Magnetism',
    'phys',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'phys_cls12_magnetism',
    'Magnetism & Matter',
    'phys',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'phys_cls12_induction',
    'Electromagnetic Induction',
    'phys',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'phys_cls12_ac',
    'Alternating Current',
    'phys',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'phys_cls12_em_waves',
    'Electromagnetic Waves',
    'phys',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'phys_cls12_ray_optics',
    'Ray Optics & Optical Instruments',
    'phys',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'phys_cls12_wave_optics',
    'Wave Optics',
    'phys',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'phys_cls12_dual_nature',
    'Dual Nature of Radiation & Matter',
    'phys',
    'Class 12',
  ),
  SyllabusChapterDefinition('phys_cls12_atoms', 'Atoms', 'phys', 'Class 12'),
  SyllabusChapterDefinition('phys_cls12_nuclei', 'Nuclei', 'phys', 'Class 12'),
  SyllabusChapterDefinition(
    'phys_cls12_semiconductors',
    'Semiconductor Electronics',
    'phys',
    'Class 12',
  ),

  // Chemistry — Class 11.
  SyllabusChapterDefinition(
    'chem_cls11_basic',
    'Basic Concepts',
    'chem',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'chem_cls11_atom',
    'Structure of Atom',
    'chem',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'chem_cls11_periodicity',
    'Classification of Elements',
    'chem',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'chem_cls11_bonding',
    'Chemical Bonding',
    'chem',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'chem_cls11_states',
    'States of Matter',
    'chem',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'chem_cls11_thermodynamics',
    'Thermodynamics',
    'chem',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'chem_cls11_equilibrium',
    'Equilibrium',
    'chem',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'chem_cls11_redox',
    'Redox Reactions',
    'chem',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'chem_cls11_hydrogen',
    'Hydrogen',
    'chem',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'chem_cls11_sblock',
    's-Block Elements',
    'chem',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'chem_cls12_pblock',
    'p-Block Elements (15-18)',
    'chem',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'chem_cls11_organic_basics',
    'Organic Chemistry Basics',
    'chem',
    'Class 11',
  ),
  SyllabusChapterDefinition(
    'chem_cls11_hydrocarbons',
    'Hydrocarbons',
    'chem',
    'Class 11',
  ),

  // Chemistry — Class 12 (chapters in the app's existing NCERT catalog).
  SyllabusChapterDefinition(
    'chem_cls12_solid',
    'Solid State',
    'chem',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'chem_cls12_solutions',
    'Solutions',
    'chem',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'chem_cls12_electrochemistry',
    'Electrochemistry',
    'chem',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'chem_cls12_kinetics',
    'Chemical Kinetics',
    'chem',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'chem_cls12_surface',
    'Surface Chemistry',
    'chem',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'chem_cls12_d_f_block',
    'd- and f-Block Elements',
    'chem',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'chem_cls12_coordination',
    'Coordination Compounds',
    'chem',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'chem_cls12_halo',
    'Haloalkanes & Haloarenes',
    'chem',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'chem_cls12_alcohols',
    'Alcohols, Phenols & Ethers',
    'chem',
    'Class 12',
  ),
  SyllabusChapterDefinition(
    'chem_cls12_carbonyl',
    'Aldehydes, Ketones & Acids',
    'chem',
    'Class 12',
  ),
  SyllabusChapterDefinition('chem_cls12_amines', 'Amines', 'chem', 'Class 12'),
  SyllabusChapterDefinition(
    'chem_cls12_biomolecules',
    'Biomolecules',
    'chem',
    'Class 12',
  ),
];
