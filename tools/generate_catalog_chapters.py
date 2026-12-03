"""Generate complete NCERT Physics and Chemistry chapter lists for the catalog."""
import json

# Complete NCERT Chemistry chapters (Class 11 + 12)
CHEMISTRY_CHAPTERS = [
    # Class 11
    ("chem_ch1", "Basic Concepts", "Mole concept and stoichiometry", "Class 11", 2),
    ("chem_ch2", "Structure of Atom", "Sub-atomic particles and quantum numbers", "Class 11", 2),
    ("chem_ch3", "Classification of Elements", "Periodic properties and trends", "Class 11", 2),
    ("chem_ch4", "Chemical Bonding", "VSEPR, hybridization, molecular orbital theory", "Class 11", 3),
    ("chem_ch5", "States of Matter", "Gas laws, liquids, solids, phase transitions", "Class 11", 2),
    ("chem_ch6", "Thermodynamics", "First/second law, enthalpy, Gibbs energy", "Class 11", 2),
    ("chem_ch7", "Equilibrium", "Chemical and ionic equilibrium, Le Chatelier", "Class 11", 3),
    ("chem_ch8", "Redox Reactions", "Oxidation numbers, balancing, applications", "Class 11", 1),
    ("chem_ch9", "Hydrogen", "Properties, isotopes, water, hydrogen peroxide", "Class 11", 1),
    ("chem_ch10", "s-Block Elements", "Group 1 & 2: properties and compounds", "Class 11", 1),
    ("chem_ch11", "p-Block Elements (13-14)", "Boron, carbon family; anomalous behaviour", "Class 11", 1),
    ("chem_ch12", "Organic Chemistry Basics", "Purification, qualitative analysis, classification", "Class 11", 2),
    ("chem_ch13", "Hydrocarbons", "Alkanes, alkenes, alkynes, aromatic hydrocarbons", "Class 11", 2),
    ("chem_ch14", "Environmental Chemistry", "Air, water, soil pollution and green chemistry", "Class 11", 1),
    # Class 12
    ("chem_ch15", "Solid State", "Crystal lattices, unit cells, defects, conductivity", "Class 12", 2),
    ("chem_ch16", "Solutions", "Colligative properties, Raoult's law, abnormal MM", "Class 12", 2),
    ("chem_ch17", "Electrochemistry", "Nernst equation, cells, conductivity, corrosion", "Class 12", 3),
    ("chem_ch18", "Chemical Kinetics", "Rate laws, order, Arrhenius, catalysis", "Class 12", 2),
    ("chem_ch19", "Surface Chemistry", "Adsorption, colloids, emulsions, catalysis", "Class 12", 2),
    ("chem_ch20", "General Principles of Isolation", "Metallurgy: extraction, refining, thermodynamic principles", "Class 12", 2),
    ("chem_ch21", "p-Block Elements (15-18)", "N, P, As, Sb, Bi; O, S, Se, Te; halogens, noble gases", "Class 12", 2),
    ("chem_ch22", "d- and f-Block Elements", "Transition metals, lanthanoids, actinoids", "Class 12", 2),
    ("chem_ch23", "Coordination Compounds", "Werner's theory, CFT, isomerism, applications", "Class 12", 3),
    ("chem_ch24", "Haloalkanes & Haloarenes", "Nucleophilic substitution, elimination, reactions", "Class 12", 2),
    ("chem_ch25", "Alcohols, Phenols & Ethers", "Preparation, properties, reactions, distinction", "Class 12", 2),
    ("chem_ch26", "Aldehydes, Ketones & Acids", "Nucleophilic addition, oxidation, acidity", "Class 12", 2),
    ("chem_ch27", "Amines", "Preparation, basicity, diazonium salts", "Class 12", 2),
    ("chem_ch28", "Biomolecules", "Carbohydrates, proteins, vitamins, nucleic acids", "Class 12", 2),
    ("chem_ch29", "Polymers", "Classification, polymerisation, commercial polymers", "Class 12", 1),
    ("chem_ch30", "Chemistry in Everyday Life", "Drugs, food additives, cleansing agents", "Class 12", 1),
]

# Complete NCERT Physics chapters (Class 11 + 12)
PHYSICS_CHAPTERS = [
    # Class 11
    ("phys_ch1", "Physical World", "Scope of physics, fundamental forces", "Class 11", 1),
    ("phys_ch2", "Units & Measurements", "SI units, dimensions, significant figures", "Class 11", 2),
    ("phys_ch3", "Motion in a Straight Line", "Kinematics of a particle in 1D", "Class 11", 2),
    ("phys_ch4", "Motion in a Plane", "Vectors, projectile and circular motion", "Class 11", 2),
    ("phys_ch5", "Laws of Motion", "Newton's laws, friction, circular motion", "Class 11", 3),
    ("phys_ch6", "Work, Energy & Power", "Work-energy theorem, conservative forces, collisions", "Class 11", 2),
    ("phys_ch7", "System of Particles & Rotation", "Centre of mass, moment of inertia, angular momentum", "Class 11", 3),
    ("phys_ch8", "Gravitation", "Universal law, orbital motion, satellites", "Class 11", 2),
    ("phys_ch9", "Mechanical Properties of Solids", "Elasticity, stress-strain, Hooke's law", "Class 11", 1),
    ("phys_ch10", "Mechanical Properties of Fluids", "Pressure, Bernoulli, viscosity, surface tension", "Class 11", 2),
    ("phys_ch11", "Thermal Properties of Matter", "Expansion, calorimetry, heat transfer", "Class 11", 1),
    ("phys_ch12", "Thermodynamics", "Zeroth to third law, heat engines, Carnot", "Class 11", 2),
    ("phys_ch13", "Kinetic Theory", "Molecular model, pressure, degrees of freedom", "Class 11", 1),
    ("phys_ch14", "Oscillations", "SHM, energy, pendulum, damped/forced", "Class 11", 2),
    ("phys_ch15", "Waves", "Wave equation, superposition, Doppler, standing waves", "Class 11", 2),
    # Class 12
    ("phys_ch16", "Electric Charges & Fields", "Coulomb's law, Gauss's law, field lines", "Class 12", 2),
    ("phys_ch17", "Electrostatic Potential & Capacitance", "Potential, energy, capacitors, dielectrics", "Class 12", 2),
    ("phys_ch18", "Current Electricity", "Ohm's law, Kirchhoff, cells, Wheatstone bridge", "Class 12", 3),
    ("phys_ch19", "Moving Charges & Magnetism", "Biot-Savart, Ampere, force on current, moving coil", "Class 12", 3),
    ("phys_ch20", "Magnetism & Matter", "Bar magnet, Earth's magnetism, hysteresis", "Class 12", 1),
    ("phys_ch21", "Electromagnetic Induction", "Faraday, Lenz, motional EMF, inductance", "Class 12", 2),
    ("phys_ch22", "Alternating Current", "Phasors, impedance, resonance, transformers", "Class 12", 2),
    ("phys_ch23", "Electromagnetic Waves", "Spectrum, propagation, Maxwell's equations", "Class 12", 1),
    ("phys_ch24", "Ray Optics & Optical Instruments", "Reflection, refraction, lenses, microscopes", "Class 12", 3),
    ("phys_ch25", "Wave Optics", "Interference, diffraction, polarisation", "Class 12", 2),
    ("phys_ch26", "Dual Nature of Radiation & Matter", "Photoelectric effect, de Broglie, Davisson-Germer", "Class 12", 2),
    ("phys_ch27", "Atoms", "Bohr model, spectra, X-rays", "Class 12", 1),
    ("phys_ch28", "Nuclei", "Radioactivity, binding energy, fission/fusion", "Class 12", 2),
    ("phys_ch29", "Semiconductor Electronics", "p-n junction, diodes, transistors, logic gates", "Class 12", 2),
]

# Generate Topic lists (one overview topic per chapter for now)
def chapter_to_dart(cid, name, desc, level, weight, subject_id):
    topic_id = f"{cid}_t1"
    return f"""      Chapter(
        id: '{cid}',
        name: '{name}',
        subjectId: '{subject_id}',
        description: '{desc}',
        classLevel: '{level}',
        weight: {weight},
        topics: [
          Topic(
            id: '{topic_id}',
            name: 'Overview',
            chapterId: '{cid}',
            questionCount: 0,
            difficulty: 'Medium',
          ),
        ],
      ),"""

def main():
    chem_blocks = "\n".join(chapter_to_dart(c, n, d, l, w, "chem") for c, n, d, l, w in CHEMISTRY_CHAPTERS)
    phys_blocks = "\n".join(chapter_to_dart(c, n, d, l, w, "phys") for c, n, d, l, w in PHYSICS_CHAPTERS)

    print("=== CHEMISTRY ===")
    print(chem_blocks)
    print("\n=== PHYSICS ===")
    print(phys_blocks)

if __name__ == "__main__":
    main()