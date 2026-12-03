#!/usr/bin/env python3
"""Generate comprehensive Physics and Chemistry study resource content for missing chapters."""

# Physics chapters content
PHYSICS_CONTENT = {
    "phys_ch1": {
        "overview": "Physical World introduces the scope of physics, fundamental forces in nature, and the scientific method that drives physical inquiry.",
        "keyFacts": [
            "Physics studies matter, energy, and their interactions across scales from subatomic to cosmic.",
            "Four fundamental forces: gravitational, electromagnetic, strong nuclear, weak nuclear (in decreasing range).",
            "Gravitational force is weakest but infinite range; strong nuclear is strongest but ~1 fm range.",
            "Unification attempts: electroweak (EM + weak) achieved; grand unification (GUT) and string theory ongoing.",
        ],
        "formulas": [],
        "diagrams": [
            "Force hierarchy diagram showing relative strengths and ranges of the four fundamental forces.",
            "Timeline of unification: Maxwell (EM) → Glashow-Salam-Weinberg (electroweak) → GUT → string theory.",
        ],
        "pyqTraps": [
            "Gravity is NOT the strongest force — it is the weakest; confusion with its cosmic dominance is a common trap.",
            "The weak force is responsible for beta decay, not strong nuclear force.",
        ],
        "revisionRules": [
            "Memorise the four forces with their relative strengths (10^-38 to 1) and ranges.",
            "Know the historical unification milestones for assertion-reason questions.",
        ],
    },
    "phys_ch4": {
        "overview": "Motion in a Plane extends kinematics to two dimensions using vectors, covering projectile motion and uniform circular motion.",
        "keyFacts": [
            "Vectors have magnitude and direction; scalars only magnitude. Vector addition follows triangle/parallelogram law.",
            "Projectile motion: horizontal velocity constant (no air resistance), vertical acceleration = g downward.",
            "Range R = (u² sin 2θ)/g; maximum height H = (u² sin² θ)/2g; time of flight T = (2u sin θ)/g.",
            "Uniform circular motion: centripetal acceleration a_c = v²/r = ω²r directed toward centre.",
        ],
        "formulas": [
            "R = (u² sin 2θ)/g",
            "H = (u² sin² θ)/2g",
            "T = (2u sin θ)/g",
            "a_c = v²/r = ω²r",
        ],
        "diagrams": [
            "Projectile trajectory showing parabolic path, velocity components at different points.",
            "Uniform circular motion: position, velocity (tangential), and acceleration (radial) vectors.",
        ],
        "pyqTraps": [
            "At the highest point of projectile, velocity is horizontal (not zero) and acceleration is g downward.",
            "Centripetal force is NOT a new force — it is the net radial component of existing forces.",
        ],
        "revisionRules": [
            "Derive range, height, and time formulas from component equations — don't just memorise.",
            "Practise vector resolution and relative velocity problems daily.",
        ],
    },
    "phys_ch5": {
        "overview": "Laws of Motion covers Newton's three laws, friction, and dynamics of circular motion — the foundation of classical mechanics.",
        "keyFacts": [
            "First law: inertia — a body remains at rest or uniform motion unless acted upon by net external force.",
            "Second law: F = dp/dt = ma (for constant mass); impulse = Δp = ∫F dt.",
            "Third law: action-reaction pairs act on DIFFERENT bodies, same magnitude, opposite direction, same line.",
            "Friction: static f_s ≤ μ_s N, kinetic f_k = μ_k N, rolling friction ≪ static friction.",
        ],
        "formulas": [
            "F = ma",
            "Impulse = Δp = F_avg Δt",
            "f_s ≤ μ_s N",
            "f_k = μ_k N",
        ],
        "diagrams": [
            "Free-body diagram (FBD) examples: block on incline, Atwood machine, horizontal circular motion with banking.",
            "Friction vs applied force graph showing static (rising) and kinetic (constant) regions.",
        ],
        "pyqTraps": [
            "Action and reaction NEVER cancel — they act on different bodies.",
            "Centripetal force in banked turn comes from normal reaction component, not friction alone.",
        ],
        "revisionRules": [
            "Draw FBD for every problem; identify all forces and their components.",
            "Distinguish between mass (scalar) and weight (vector = mg).",
        ],
    },
    "phys_ch6": {
        "overview": "Work, Energy & Power introduces work-energy theorem, conservative forces, potential energy, and collision dynamics.",
        "keyFacts": [
            "Work done by a force: W = F·s = F s cos θ. Work by variable force: W = ∫F·ds.",
            "Work-energy theorem: W_net = ΔK. Conservative forces: W depends only on endpoints; path independent.",
            "Potential energy: U = -W_conservative. Total mechanical energy E = K + U conserved if only conservative forces act.",
            "Collisions: momentum always conserved; kinetic energy conserved only in elastic collisions. e = relative speed of separation / approach.",
        ],
        "formulas": [
            "W = ∫F·ds",
            "W_net = ΔK",
            "E = K + U",
            "e = v_sep / v_app",
        ],
        "diagrams": [
            "Potential energy curve U(x) showing stable/unstable equilibrium points (min/max of U).",
            "Collision types: perfectly elastic (e=1), partially elastic (0<e<1), perfectly inelastic (e=0).",
        ],
        "pyqTraps": [
            "Work done by centripetal force is zero (force ⊥ displacement) — do not confuse with tension work.",
            "In inelastic collisions, kinetic energy is NOT conserved but momentum IS — option may swap them.",
        ],
        "revisionRules": [
            "Classify forces as conservative/non-conservative before applying energy conservation.",
            "Use coefficient of restitution formula for 1D collisions to find final velocities.",
        ],
    },
    "phys_ch7": {
        "overview": "System of Particles & Rotation covers centre of mass, moment of inertia, angular momentum, and rotational dynamics.",
        "keyFacts": [
            "Centre of mass: r_cm = Σ m_i r_i / Σ m_i. Motion of CM follows F_ext = M a_cm regardless of internal forces.",
            "Moment of inertia: I = Σ m_i r_i² (discrete) or ∫ r² dm (continuous). Parallel axis: I = I_cm + Md².",
            "Torque: τ = r × F. Angular momentum: L = r × p = Iω (for symmetric body). Conservation of L if τ_ext = 0.",
            "Rolling without slipping: v = Rω, a = Rα. KE_rolling = ½ Mv² + ½ Iω² = ½ Mv²(1 + I/MR²).",
        ],
        "formulas": [
            "r_cm = Σ m_i r_i / M",
            "I = Σ m_i r_i²",
            "I = I_cm + Md² (parallel axis)",
            "τ = r × F = Iα",
            "L = Iω",
        ],
        "diagrams": [
            "Moment of inertia table for common shapes: ring, disc, sphere, rod (through centre and end).",
            "Rolling on incline: force diagram showing friction direction (up for pure rolling down).",
        ],
        "pyqTraps": [
            "Moment of inertia depends on axis — same object has different I for different axes.",
            "Friction in pure rolling can be UP or DOWN the incline depending on I/MR² — not always opposite motion.",
        ],
        "revisionRules": [
            "Memorise I for ring (MR²), disc (½MR²), solid sphere (⅖MR²), hollow sphere (⅔MR²).",
            "Use parallel axis theorem correctly: distance is between axes, not from centre.",
        ],
    },
    "phys_ch8": {
        "overview": "Gravitation covers Newton's universal law, gravitational field and potential, Kepler's laws, and satellite motion.",
        "keyFacts": [
            "Universal law: F = G m₁ m₂ / r². G = 6.67×10⁻¹¹ N·m²/kg². Force is always attractive, obeys inverse square.",
            "Gravitational field: g = GM/r² (field strength); potential: V = -GM/r (zero at infinity).",
            "Kepler's laws: 1) Elliptical orbits with Sun at focus. 2) Equal areas in equal times (angular momentum conservation). 3) T² ∝ r³.",
            "Orbital velocity: v₀ = √(GM/r). Escape velocity: v_e = √(2GM/r) = √2 v₀. Time period: T = 2π√(r³/GM).",
        ],
        "formulas": [
            "F = G m₁ m₂ / r²",
            "g = GM/r²",
            "V = -GM/r",
            "v₀ = √(GM/r)",
            "v_e = √(2GM/r)",
            "T² = 4π²r³/GM",
        ],
        "diagrams": [
            "Gravitational field lines (radial inward) and equipotential surfaces (spherical).",
            "Satellite orbits: circular, elliptical, geostationary (equatorial, T=24h, h≈36000 km).",
        ],
        "pyqTraps": [
            "Potential is NEGATIVE (bound system); do not write positive values for V.",
            "Kepler's 2nd law implies angular momentum conservation — trap: 'areal velocity is constant' means dA/dt = L/2m.",
        ],
        "revisionRules": [
            "Derive orbital velocity and escape velocity from energy conservation.",
            "Know the relation: v_e = √2 v₀ and T² ∝ r³ for circular orbits.",
        ],
    },
    "phys_ch9": {
        "overview": "Mechanical Properties of Solids introduces stress, strain, elastic moduli, and Hooke's law for deformable bodies.",
        "keyFacts": [
            "Stress = F/A (normal or shear). Strain = ΔL/L (longitudinal), ΔV/V (volumetric), θ (shear).",
            "Hooke's law: stress ∝ strain within elastic limit. Moduli: Young's Y = stress/strain, Bulk B = -V ΔP/ΔV, Shear η = shear stress/shear strain.",
            "Poisson's ratio: σ = -lateral strain/longitudinal strain (0 ≤ σ ≤ 0.5). Elastic energy density = ½ stress × strain.",
            "Elastic after-effect, fatigue, hysteresis. Breaking stress = ultimate tensile strength.",
        ],
        "formulas": [
            "Y = (F/A) / (ΔL/L) = FL/AΔL",
            "B = -V ΔP/ΔV",
            "η = (F/A) / θ",
            "U = ½ stress × strain = ½ Y (strain)²",
        ],
        "diagrams": [
            "Stress-strain curve: elastic region, yield point, plastic region, fracture point.",
            "Wire under load showing longitudinal extension and lateral contraction (Poisson effect).",
        ],
        "pyqTraps": [
            "Young's modulus is MATERIAL property (independent of dimensions); spring constant k = YA/L depends on geometry.",
            "Bulk modulus applies to uniform compression (fluids too); shear modulus only for solids.",
        ],
        "revisionRules": [
            "Memorise the three moduli and their definitions; know Y for steel (~2×10¹¹ Pa).",
            "Distinguish stress (cause) from strain (effect) in MCQs.",
        ],
    },
    "phys_ch10": {
        "overview": "Mechanical Properties of Fluids covers pressure, Pascal's law, Archimedes' principle, Bernoulli's theorem, and viscosity.",
        "keyFacts": [
            "Pressure in fluid at depth: P = P₀ + ρgh. Pascal's law: pressure change transmitted undiminished in enclosed fluid.",
            "Archimedes' principle: buoyant force = weight of displaced fluid. Floatation: weight = buoyant force.",
            "Bernoulli's equation: P + ½ρv² + ρgh = constant along a streamline (ideal, steady, incompressible flow).",
            "Viscosity: η = (F/A) / (dv/dy). Stokes' law: F_drag = 6πηrv (terminal velocity v_t = 2r²ρg/9η). Surface tension: S = F/L.",
        ],
        "formulas": [
            "P = P₀ + ρgh",
            "F_b = ρ_fluid V_submerged g",
            "P + ½ρv² + ρgh = constant",
            "η = (F/A) / (dv/dy)",
            "F_drag = 6πηrv",
            "Excess pressure: bubble 4S/R, droplet 2S/R",
        ],
        "diagrams": [
            "Venturi meter and pitot tube applications of Bernoulli.",
            "Terminal velocity: forces balance (weight = buoyancy + viscous drag).",
        ],
        "pyqTraps": [
            "Bernoulli applies ONLY to ideal, incompressible, steady, non-viscous flow along a streamline.",
            "Excess pressure inside soap bubble is 4S/R (two surfaces), droplet is 2S/R (one surface) — classic factor of 2 trap.",
        ],
        "revisionRules": [
            "Derive Torricelli's law (v = √2gh) from Bernoulli for tank with small orifice.",
            "Know when to apply Pascal (hydraulic press) vs Archimedes (floatation) vs Bernoulli (flow).",
        ],
    },
    "phys_ch11": {
        "overview": "Thermal Properties of Matter covers thermal expansion, calorimetry, heat transfer modes, and Newton's law of cooling.",
        "keyFacts": [
            "Linear expansion: ΔL = αLΔT. Area: ΔA = βAΔT (β ≈ 2α). Volume: ΔV = γVΔT (γ ≈ 3α). Anomalous expansion of water (density max at 4°C).",
            "Calorimetry: Q = mcΔT (no phase change), Q = mL (phase change). Latent heats: L_fusion, L_vaporisation.",
            "Heat transfer: conduction (Fourier's law Q/t = kAΔT/d), convection (fluid motion), radiation (Stefan-Boltzmann: P = eσAT⁴).",
            "Newton's law of cooling: dT/dt = -k(T - T₀) for small ΔT. Wien's displacement: λ_max T = b.",
        ],
        "formulas": [
            "ΔL = αLΔT",
            "ΔV = γVΔT",
            "Q = mcΔT",
            "Q/t = kAΔT/d",
            "P = eσAT⁴",
            "dT/dt = -k(T - T₀)",
            "λ_max T = 2.898×10⁻³ m·K",
        ],
        "diagrams": [
            "Three modes of heat transfer in a single diagram: conduction through rod, convection in fluid, radiation from hot surface.",
            "Cooling curve showing exponential decay with Newton's law.",
        ],
        "pyqTraps": [
            "Thermal conductivity k is for conduction only; do not apply to convection/radiation.",
            "Wien's law gives peak WAVELENGTH (not frequency); frequency peak is at different position.",
        ],
        "revisionRules": [
            "Memorise α, β, γ relations and water anomaly at 4°C.",
            "Distinguish steady-state conduction (Q/t constant) from transient cooling.",
        ],
    },
    "phys_ch12": {
        "overview": "Thermodynamics introduces the laws of thermodynamics, heat engines, refrigerators, and Carnot efficiency.",
        "keyFacts": [
            "Zeroth law: thermal equilibrium is transitive → defines temperature. First law: ΔU = Q - W (energy conservation).",
            "Second law: Kelvin-Planck (no 100% efficient heat engine) and Clausius (heat cannot flow cold→hot without work).",
            "Processes: isothermal (PV=const), adiabatic (PV^γ=const), isobaric, isochoric. Work done: W = ∫PdV.",
            "Heat engine efficiency: η = 1 - Q₂/Q₁ = 1 - T₂/T₁ (Carnot). Refrigerator COP = Q₂/W = T₂/(T₁-T₂).",
        ],
        "formulas": [
            "ΔU = Q - W",
            "PV^γ = const (adiabatic)",
            "W = ∫PdV",
            "η_Carnot = 1 - T₂/T₁",
            "COP_ref = T₂/(T₁ - T₂)",
            "COP_hp = T₁/(T₁ - T₂)",
        ],
        "diagrams": [
            "PV diagrams for Carnot cycle (two isotherms + two adiabats) and other cycles.",
            "Energy flow diagram: Q₁ from hot reservoir → W output + Q₂ to cold reservoir.",
        ],
        "pyqTraps": [
            "In first law, Q is heat ADDED to system, W is work DONE BY system — sign conventions matter.",
            "Carnot efficiency depends ONLY on reservoir temperatures; no real engine can exceed it.",
        ],
        "revisionRules": [
            "Draw PV diagrams for all four basic processes and compute work done as area under curve.",
            "Remember: T must be in Kelvin for Carnot efficiency and COP formulas.",
        ],
    },
    "phys_ch13": {
        "overview": "Kinetic Theory relates macroscopic gas properties to microscopic molecular motion, deriving pressure and temperature from molecular statistics.",
        "keyFacts": [
            "Ideal gas assumptions: point particles, no intermolecular forces, elastic collisions, negligible volume.",
            "Pressure from momentum transfer: P = ⅓ ρ v_rms² = ⅓ (Nm/V) v_rms². Combined with PV = nRT → ½ m v_rms² = ³/₂ kT.",
            "Degrees of freedom: f = 3 (trans) + 2 (rot, linear) or 3 (rot, non-linear) + vibrational (high T). Equipartition: ½ kT per quadratic dof.",
            "Specific heats: C_v = f/2 R, C_p = C_v + R, γ = C_p/C_v. Monoatomic: f=3, γ=5/3; Diatomic: f=5 (room T), γ=7/5.",
        ],
        "formulas": [
            "P = ⅓ ρ v_rms²",
            "½ m v_rms² = ³/₂ kT",
            "C_v = f/2 R",
            "C_p = C_v + R",
            "γ = C_p/C_v",
        ],
        "diagrams": [
            "Maxwell-Boltzmann speed distribution curve showing v_p, v_avg, v_rms.",
            "Degrees of freedom vs temperature showing stepwise activation of rotational and vibrational modes.",
        ],
        "pyqTraps": [
            "v_rms > v_avg > v_mp (most probable speed) — order matters in MCQs.",
            "γ for diatomic gas is 7/5 ONLY at room temperature; at high T it drops as vibrational modes activate.",
        ],
        "revisionRules": [
            "Derive pressure formula from momentum change in cubic container.",
            "Memorise γ values: monoatomic 5/3, diatomic 7/5, polyatomic 4/3 (approx).",
        ],
    },
    "phys_ch14": {
        "overview": "Oscillations covers simple harmonic motion (SHM), energy in SHM, damped and forced oscillations, and resonance.",
        "keyFacts": [
            "SHM definition: F = -kx, a = -ω²x. Solution: x = A sin(ωt + φ). Period T = 2π/ω = 2π√(m/k).",
            "Energy: total E = ½ kA² = ½ mv_max². KE = ½ k(A² - x²), PE = ½ kx². Average KE = average PE = ¼ kA².",
            "Spring combinations: series 1/k_eq = Σ 1/k_i, parallel k_eq = Σ k_i. Simple pendulum: T = 2π√(L/g) (small angle).",
            "Damped: amplitude decays exponentially. Forced: resonance when ω_drive ≈ ω_natural. Quality factor Q = ω₀/Δω.",
        ],
        "formulas": [
            "x = A sin(ωt + φ)",
            "ω = √(k/m)",
            "T = 2π√(m/k)",
            "E = ½ kA²",
            "T_pendulum = 2π√(L/g)",
            "1/k_eq = Σ 1/k_i (series)",
        ],
        "diagrams": [
            "Phase space diagram (x vs v) showing elliptical trajectory for SHM.",
            "Resonance curve: amplitude vs driving frequency for different damping values.",
        ],
        "pyqTraps": [
            "Pendulum period is independent of mass and amplitude (for small angles) — changing mass does NOT change T.",
            "In forced oscillations, resonance frequency shifts slightly below natural frequency for damped systems.",
        ],
        "revisionRules": [
            "Distinguish between angular frequency ω and frequency f = ω/2π.",
            "For springs: series reduces stiffness, parallel increases stiffness.",
        ],
    },
    "phys_ch15": {
        "overview": "Waves covers wave equation, superposition, standing waves, Doppler effect, and sound intensity.",
        "keyFacts": [
            "Wave equation: y = A sin(kx - ωt + φ). Wave speed: v = ω/k = fλ = √(T/μ) for string, √(B/ρ) for fluid.",
            "Superposition: y = y₁ + y₂. Standing waves: y = 2A sin(kx) cos(ωt). Nodes (x=0) and antinodes (max amplitude).",
            "Organ pipes: open both ends f_n = nv/2L (n=1,2,3...); closed one end f_n = nv/4L (n=1,3,5...). End correction: L_eff = L + 0.6r.",
            "Doppler effect: f' = f (v ± v₀)/(v ∓ v_s). Sound intensity: I = P/4πr², β = 10 log₁₀(I/I₀) dB.",
        ],
        "formulas": [
            "v = fλ = √(T/μ)",
            "f_open = nv/2L",
            "f_closed = nv/4L (n odd)",
            "f' = f (v ± v₀)/(v ∓ v_s)",
            "β = 10 log₁₀(I/I₀)",
        ],
        "diagrams": [
            "Standing wave patterns for string fixed at both ends and organ pipes (open-open, closed-open).",
            "Doppler effect: source moving toward/away from stationary observer.",
        ],
        "pyqTraps": [
            "Closed pipe only supports ODD harmonics (n=1,3,5...); open pipe supports ALL (n=1,2,3...).",
            "In Doppler formula, signs depend on RELATIVE motion: observer toward source → +v₀ in numerator.",
        ],
        "revisionRules": [
            "Memorise standing wave patterns for n=1,2,3 for both pipe types.",
            "Practise Doppler sign conventions with all four cases (source/observer moving toward/away).",
        ],
    },
    "phys_ch16": {
        "overview": "Electric Charges & Fields introduces Coulomb's law, electric field, Gauss's law, and electric dipoles.",
        "keyFacts": [
            "Coulomb's law: F = k q₁ q₂ / r² (k = 1/4πε₀ = 9×10⁹ N·m²/C²). Force is central, conservative, obeys superposition.",
            "Electric field: E = F/q = kq/r² (point charge). Field lines: start on +q, end on -q, density ∝ |E|.",
            "Gauss's law: ∮ E·dA = Q_enclosed/ε₀. Useful for symmetric charge distributions: sphere, infinite line, infinite plane.",
            "Dipole: p = q·2a (direction -q to +q). E on axis: 2kp/r³; equatorial: kp/r³. Torque τ = p×E, U = -p·E.",
        ],
        "formulas": [
            "F = k q₁ q₂ / r²",
            "E = kq/r²",
            "∮ E·dA = Q_enc/ε₀",
            "E_axis = 2kp/r³",
            "E_eq = kp/r³",
            "τ = p×E",
            "U = -p·E",
        ],
        "diagrams": [
            "Gaussian surfaces for sphere (concentric), infinite line (cylindrical), infinite plane (pillbox).",
            "Dipole field lines and equipotential surfaces.",
        ],
        "pyqTraps": [
            "Gauss's law gives TOTAL flux; symmetry is needed to extract E. Without symmetry, ∮E·dA = Q_enc/ε₀ is true but not useful for finding E.",
            "Electric field INSIDE a conductor in electrostatic equilibrium is ZERO — not just at centre, everywhere inside.",
        ],
        "revisionRules": [
            "Memorise E for infinite line (λ/2πε₀r), infinite plane (σ/2ε₀), sphere (kQ/r² outside, 0 inside).",
            "Practise choosing correct Gaussian surface for each symmetry.",
        ],
    },
    "phys_ch17": {
        "overview": "Electrostatic Potential & Capacitance covers electric potential, equipotential surfaces, capacitors, and dielectrics.",
        "keyFacts": [
            "Potential: V = kq/r (point charge). Potential difference: V_B - V_A = -∫_A^B E·dl. Equipotential surfaces ⊥ E-field lines.",
            "Capacitance: C = Q/V. Parallel plate: C = ε₀A/d. Series: 1/C_eq = Σ 1/C_i. Parallel: C_eq = Σ C_i.",
            "Energy stored: U = ½ CV² = ½ Q²/C = ½ QV. Energy density: u = ½ ε₀E². Force on dielectric: F = ½ V² dC/dx.",
            "Dielectric: C = K C₀. Polarisation P = ε₀(K-1)E. Displacement D = ε₀E + P = ε₀KE.",
        ],
        "formulas": [
            "V = kq/r",
            "C = ε₀A/d",
            "1/C_eq = Σ 1/C_i",
            "U = ½ CV²",
            "C = K C₀",
        ],
        "diagrams": [
            "Capacitor combinations: series and parallel with charge/voltage distribution.",
            "Dielectric insertion: constant Q (isolated) vs constant V (battery connected) — different energy outcomes.",
        ],
        "pyqTraps": [
            "In series, CHARGE is same on all capacitors; in parallel, VOLTAGE is same. Reverse is a classic trap.",
            "When dielectric inserted with battery connected: V constant → Q increases, U increases. Isolated: Q constant → V decreases, U decreases.",
        ],
        "revisionRules": [
            "Derive energy formulas from U = ∫ V dQ.",
            "Know the difference between isolated and battery-connected capacitor scenarios for dielectric insertion.",
        ],
    },
    "phys_ch18": {
        "overview": "Current Electricity covers Ohm's law, Kirchhoff's laws, cells in series/parallel, Wheatstone bridge, and potentiometer.",
        "keyFacts": [
            "Ohm's law: V = IR. Resistance: R = ρL/A. Temperature coefficient: R_T = R₀[1 + α(T - T₀)].",
            "Kirchhoff's laws: junction rule (ΣI = 0, charge conservation), loop rule (ΣV = 0, energy conservation).",
            "Cells: series E_eq = ΣE_i, r_eq = Σr_i. Parallel (identical): E_eq = E, r_eq = r/n. Mixed grouping optimisation.",
            "Wheatstone bridge: balance when P/Q = R/S. Potentiometer: measures emf without drawing current; gradient = V/L.",
        ],
        "formulas": [
            "V = IR",
            "R = ρL/A",
            "R_T = R₀[1 + α(T - T₀)]",
            "P/Q = R/S (Wheatstone balance)",
            "Potentiometer: E = k·l (k = V/L)",
        ],
        "diagrams": [
            "Wheatstone bridge circuit with galvanometer at balance point.",
            "Potentiometer circuit: driver cell, wire, test cell, galvanometer, jockey.",
        ],
        "pyqTraps": [
            "Potentiometer measures emf (not terminal voltage) because no current flows through test cell at balance.",
            "In Wheatstone bridge, balance condition is INDEPENDENT of battery emf — only depends on four resistances.",
        ],
        "revisionRules": [
            "Apply Kirchhoff's laws systematically: assign current directions, write junction equations, then loop equations.",
            "For potentiometer, remember: balance length ∝ emf of test cell.",
        ],
    },
    "phys_ch19": {
        "overview": "Moving Charges & Magnetism covers magnetic force on charges/currents, Biot-Savart law, Ampere's law, and moving coil galvanometer.",
        "keyFacts": [
            "Lorentz force: F = q(E + v×B). Magnetic force does NO work (F ⊥ v). Radius: r = mv/qB. Cyclotron frequency: f = qB/2πm.",
            "Force on current element: dF = I dl×B. Force between parallel wires: F/L = μ₀I₁I₂/2πd (attract if same direction).",
            "Biot-Savart: dB = (μ₀/4π) I (dl×r̂)/r². Ampere's law: ∮ B·dl = μ₀I_enclosed. Applications: infinite wire, solenoid, toroid.",
            "Solenoid: B = μ₀nI (inside, uniform). Toroid: B = μ₀NI/2πr. Moving coil galvanometer: torque τ = NIAB sin θ.",
        ],
        "formulas": [
            "F = q(v×B)",
            "r = mv/qB",
            "F/L = μ₀I₁I₂/2πd",
            "dB = (μ₀/4π) I (dl×r̂)/r²",
            "∮ B·dl = μ₀I_enc",
            "B_solenoid = μ₀nI",
        ],
        "diagrams": [
            "Right-hand rules: thumb = current, fingers = B field (wire); Fleming's left hand rule for force.",
            "Magnetic field lines for solenoid, toroid, and parallel wires.",
        ],
        "pyqTraps": [
            "Magnetic force is ALWAYS perpendicular to velocity → NO work done, kinetic energy constant.",
            "Ampere's law applies to TOTAL current enclosed; for solenoid, multiply by number of turns per unit length n.",
        ],
        "revisionRules": [
            "Memorise B for infinite wire (μ₀I/2πr), centre of loop (μ₀I/2R), solenoid (μ₀nI).",
            "Practise Fleming's left-hand rule for motor effect direction.",
        ],
    },
    "phys_ch20": {
        "overview": "Magnetism & Matter covers bar magnets, Earth's magnetism, magnetic materials, and hysteresis.",
        "keyFacts": [
            "Bar magnet equivalent to solenoid. Magnetic moment M = NIA. Field on axis: B = μ₀/4π 2M/r³. Equatorial: B = μ₀/4π M/r³.",
            "Earth's magnetism: declination D (magnetic vs true north), inclination I (dip angle), horizontal component H = B cos I.",
            "Magnetic materials: diamagnetic (χ<0, μ<μ₀, repelled), paramagnetic (χ>0 small, μ>μ₀, weakly attracted), ferromagnetic (χ>>0, μ>>μ₀, strongly attracted, hysteresis).",
            "Curie's law: χ = C/T for paramagnets. Curie temperature T_c: ferromagnet → paramagnet above T_c. Hysteresis loop: retentivity, coercivity.",
        ],
        "formulas": [
            "B_axis = μ₀/4π 2M/r³",
            "B_eq = μ₀/4π M/r³",
            "H = B cos I",
            "χ = C/T (Curie's law)",
        ],
        "diagrams": [
            "Earth's magnetic elements: declination, inclination, horizontal/vertical components.",
            "Hysteresis loop M vs H showing saturation, retentivity, coercivity.",
        ],
        "pyqTraps": [
            "Diamagnetic materials have NEGATIVE susceptibility — they are repelled by magnetic fields (e.g., bismuth, superconductors).",
            "Curie's law χ = C/T applies ONLY to paramagnets; ferromagnets do not follow it above T_c (they follow Curie-Weiss law).",
        ],
        "revisionRules": [
            "Classify materials by sign and magnitude of χ and μ.",
            "Know the hysteresis loop parameters: saturation magnetisation, remanence, coercive field.",
        ],
    },
    "phys_ch21": {
        "overview": "Electromagnetic Induction covers Faraday's law, Lenz's law, motional emf, inductance, and AC generators.",
        "keyFacts": [
            "Faraday's law: ε = -dΦ/dt. Lenz's law: induced current opposes the change in flux (energy conservation).",
            "Motional emf: ε = Bℓv (rod moving perpendicular to B). Rotating rod: ε = ½ BωL². Eddy currents: induced circulating currents in bulk conductors.",
            "Self-inductance: Φ = LI, ε = -L dI/dt. Energy stored: U = ½ LI². Mutual inductance: M = Φ₂₁/I₁ = Φ₁₂/I₂.",
            "AC generator: ε = ε₀ sin ωt, ε₀ = NBAω. Transformer: V_s/V_p = N_s/N_p = I_p/I_s (ideal). Efficiency = P_out/P_in.",
        ],
        "formulas": [
            "ε = -dΦ/dt",
            "ε = Bℓv",
            "U = ½ LI²",
            "ε₀ = NBAω",
            "V_s/V_p = N_s/N_p",
        ],
        "diagrams": [
            "Lenz's law scenarios: magnet approaching/away from loop, current increasing/decreasing in nearby wire.",
            "AC generator: rotating coil in magnetic field, slip rings, output sinusoidal emf.",
        ],
        "pyqTraps": [
            "The minus sign in Faraday's law is Lenz's law — direction of induced current, not magnitude.",
            "Motional emf exists even without a closed circuit (potential difference across rod ends).",
        ],
        "revisionRules": [
            "Apply Lenz's law in three steps: (1) direction of B, (2) change in flux, (3) induced current to oppose change.",
            "Distinguish between self-inductance (single coil) and mutual inductance (two coils).",
        ],
    },
    "phys_ch22": {
        "overview": "Alternating Current covers phasors, impedance, resonance, power factor, and transformers.",
        "keyFacts": [
            "AC quantities: instantaneous i = i₀ sin ωt. RMS: i_rms = i₀/√2. Average over half cycle: i_avg = 2i₀/π.",
            "Phasors: voltage and current represented as rotating vectors. Phase difference φ: V leads I by φ for inductor, lags for capacitor.",
            "Impedance: Z = √(R² + (X_L - X_C)²), X_L = ωL, X_C = 1/ωC. Resonance: X_L = X_C → ω₀ = 1/√(LC), Z_min = R.",
            "Power: P_avg = V_rms I_rms cos φ = I_rms² R. Power factor = cos φ. Q factor = ω₀L/R = 1/ω₀CR. Transformer losses: core, copper, flux leakage.",
        ],
        "formulas": [
            "i_rms = i₀/√2",
            "X_L = ωL, X_C = 1/ωC",
            "Z = √(R² + (X_L - X_C)²)",
            "ω₀ = 1/√(LC)",
            "P_avg = V_rms I_rms cos φ",
            "Q = ω₀L/R",
        ],
        "diagrams": [
            "Phasor diagrams for R, L, C, RL, RC, RLC circuits.",
            "Resonance curve: current vs frequency for different R values (sharpness increases as R decreases).",
        ],
        "pyqTraps": [
            "At resonance, impedance is MINIMUM (Z = R) and current is MAXIMUM — power factor = 1 (purely resistive).",
            "Capacitive reactance DECREASES with frequency (X_C = 1/ωC); inductive reactance INCREASES (X_L = ωL).",
        ],
        "revisionRules": [
            "Memorise phase relationships: V leads I by 90° in L, V lags I by 90° in C.",
            "Quality factor Q = ω₀L/R = voltage across L or C at resonance / applied voltage.",
        ],
    },
    "phys_ch23": {
        "overview": "Electromagnetic Waves covers Maxwell's equations, displacement current, EM spectrum, and wave propagation.",
        "keyFacts": [
            "Maxwell's correction: displacement current I_d = ε₀ dΦ_E/dt. Completes Ampere's law: ∮ B·dl = μ₀(I + I_d).",
            "EM wave: E and B perpendicular to each other and to propagation direction. E = cB, c = 1/√(μ₀ε₀) = 3×10⁸ m/s.",
            "Spectrum (increasing frequency/energy): radio, microwave, infrared, visible, UV, X-ray, gamma. Energy: E = hf = hc/λ.",
            "Intensity: I = ½ ε₀ E₀² c = P/A. Radiation pressure: p = I/c (absorbing), 2I/c (reflecting).",
        ],
        "formulas": [
            "c = 1/√(μ₀ε₀)",
            "E = cB",
            "E = hf = hc/λ",
            "I = ½ ε₀ E₀² c",
            "p = I/c (absorb), 2I/c (reflect)",
        ],
        "diagrams": [
            "EM spectrum with wavelength/frequency/energy ranges and typical sources/detectors.",
            "E and B fields in EM wave: in phase, perpendicular, E×B direction = propagation.",
        ],
        "pyqTraps": [
            "Displacement current is NOT a real current of moving charges — it is a time-varying electric field producing magnetic field.",
            "E and B in EM wave are IN PHASE (not 90° out of phase) — their magnitudes peak simultaneously.",
        ],
        "revisionRules": [
            "Memorise spectrum order: R M I V U X G (radio, micro, IR, visible, UV, X-ray, gamma).",
            "Know typical wavelengths: visible 400-700 nm, microwave ~cm, X-ray ~Å.",
        ],
    },
    "phys_ch24": {
        "overview": "Ray Optics & Optical Instruments covers reflection, refraction, lenses, mirrors, and optical instruments.",
        "keyFacts": [
            "Mirror formula: 1/v + 1/u = 1/f = 2/R. Magnification: m = -v/u. Sign convention: Cartesian (real is positive).",
            "Refraction: n₁ sin i = n₂ sin r. Apparent depth = real depth / n. Total internal reflection: i > i_c where sin i_c = 1/n.",
            "Lens formula: 1/v - 1/u = 1/f. Lens maker's formula: 1/f = (n-1)(1/R₁ - 1/R₂). Power P = 1/f (dioptre).",
            "Optical instruments: microscope (objective + eyepiece), telescope (objective + eyepiece), angular magnification. Resolving power ∝ λ/D.",
        ],
        "formulas": [
            "1/v + 1/u = 1/f (mirror)",
            "1/v - 1/u = 1/f (lens)",
            "m = -v/u",
            "n₁ sin i = n₂ sin r",
            "P = 1/f",
            "M = m_obj × m_eye",
        ],
        "diagrams": [
            "Ray diagrams for mirrors (concave/convex) and lenses (converging/diverging) for all object positions.",
            "Compound microscope and astronomical telescope ray diagrams showing final image at infinity.",
        ],
        "pyqTraps": [
            "Sign convention is CRITICAL: Cartesian (distances measured from pole, +ve in direction of incident light) is standard in NCERT.",
            "Total internal reflection ONLY occurs when light travels from denser to rarer medium (n₁ > n₂).",
        ],
        "revisionRules": [
            "Draw ray diagrams for ALL cases: mirror (u=∞, >C, =C, C>u>F, =F, <F) and lens.",
            "Lens combination in contact: P_eq = Σ P_i, f_eq = 1/Σ P_i.",
        ],
    },
    "phys_ch25": {
        "overview": "Wave Optics covers interference, diffraction, polarisation, and resolving power.",
        "keyFacts": [
            "Interference: Young's double slit: y = nλD/d (bright), y = (n+½)λD/d (dark). Fringe width β = λD/d. Coherent sources required.",
            "Diffraction: single slit minima at a sin θ = nλ (n≠0). Central maximum width = 2λD/a. Diffraction limit: θ = 1.22λ/D.",
            "Polarisation: transverse waves can be polarised. Malus' law: I = I₀ cos²θ. Brewster's law: tan i_p = n (reflected ray polarised).",
            "Resolving power: Rayleigh criterion θ = 1.22λ/D. Doppler effect in light: Δλ/λ = v/c (non-relativistic).",
        ],
        "formulas": [
            "β = λD/d",
            "a sin θ = nλ (diffraction minima)",
            "I = I₀ cos²θ (Malus)",
            "tan i_p = n (Brewster)",
            "θ = 1.22λ/D (Rayleigh)",
        ],
        "diagrams": [
            "Young's double slit interference pattern and single slit diffraction envelope.",
            "Polarisation by reflection at Brewster's angle.",
        ],
        "pyqTraps": [
            "In Young's double slit, fringe width β ∝ λD/d. If slit separation d increases, β decreases.",
            "Diffraction and interference are different: diffraction is bending around obstacles; interference is superposition of waves.",
        ],
        "revisionRules": [
            "Distinguish interference (superposition from two coherent sources) from diffraction (bending at single aperture).",
            "Brewster's angle: reflected ray is perfectly polarised parallel to interface; tan i_p = n₂/n₁.",
        ],
    },
    "phys_ch26": {
        "overview": "Dual Nature of Radiation & Matter covers photoelectric effect, matter waves, de Broglie hypothesis, and Davisson-Germer experiment.",
        "keyFacts": [
            "Photoelectric effect: E_photon = hf. K_max = hf - φ (work function). Threshold frequency f₀ = φ/h. Einstein's equation: K_max = h(f - f₀).",
            "Stopping potential: eV_s = K_max. Slope of V_s vs f gives h/e. Intensity affects photocurrent, NOT K_max.",
            "de Broglie hypothesis: λ = h/p = h/√(2mK). Electron microscope uses matter waves for high resolution.",
            "Davisson-Germer: electron diffraction from Ni crystal confirmed λ = h/p. Bragg's law: 2d sin θ = nλ.",
        ],
        "formulas": [
            "K_max = hf - φ",
            "eV_s = K_max",
            "λ = h/p = h/√(2mK)",
            "2d sin θ = nλ",
        ],
        "diagrams": [
            "Photoelectric effect: K_max vs f graph (linear, threshold f₀, slope h).",
            "Davisson-Germer setup: electron gun, Ni crystal, detector, polar graph of intensity vs angle.",
        ],
        "pyqTraps": [
            "K_max depends on FREQUENCY (not intensity). Intensity increases NUMBER of photoelectrons (current), not their energy.",
            "Stopping potential measures K_max; it is independent of intensity — increasing intensity does not change V_s.",
        ],
        "revisionRules": [
            "Memorise Einstein's photoelectric equation and its graph: linear, slope h, intercept -φ on energy axis.",
            "de Broglie wavelength decreases with increasing kinetic energy (λ ∝ 1/√K).",
        ],
    },
    "phys_ch27": {
        "overview": "Atoms covers Rutherford scattering, Bohr model, hydrogen spectrum, and X-ray production.",
        "keyFacts": [
            "Rutherford: α-scattering showed nucleus (small, dense, positive). Impact parameter b vs scattering angle θ: b ∝ cot(θ/2).",
            "Bohr model: quantised angular momentum mvr = nħ. Energy levels: E_n = -13.6/n² eV. Radius: r_n = n²a₀ (a₀ = 0.53 Å).",
            "Hydrogen spectrum: Lyman (n→1, UV), Balmer (n→2, visible), Paschen (n→3, IR). 1/λ = R(1/n₁² - 1/n₂²), R = 1.097×10⁷ m⁻¹.",
            "X-rays: produced by high-energy electrons hitting metal target. Continuous (bremsstrahlung) + characteristic lines (Kα, Kβ). Moseley's law: √ν = a(Z - b).",
        ],
        "formulas": [
            "E_n = -13.6/n² eV",
            "r_n = n²a₀",
            "1/λ = R(1/n₁² - 1/n₂²)",
            "√ν = a(Z - b) (Moseley)",
        ],
        "diagrams": [
            "Hydrogen energy level diagram showing transitions for Lyman, Balmer, Paschen series.",
            "X-ray spectrum: continuous background + sharp characteristic peaks.",
        ],
        "pyqTraps": [
            "Bohr model applies ONLY to hydrogen-like (one-electron) systems; fails for multi-electron atoms.",
            "Lyman series is UV (not visible); Balmer is visible; Paschen/Brackett/Pfund are IR.",
        ],
        "revisionRules": [
            "Memorise Rydberg formula and series limits: Lyman (∞→1), Balmer (∞→2), etc.",
            "Moseley's law: Kα line frequency ∝ (Z-1)²; characteristic X-rays depend on atomic number.",
        ],
    },
    "phys_ch28": {
        "overview": "Nuclei covers nuclear structure, radioactivity, nuclear reactions, fission, fusion, and binding energy.",
        "keyFacts": [
            "Nucleus: Z protons, N neutrons, A = Z+N. Radius: R = R₀A¹ᐟ³ (R₀ ≈ 1.2 fm). Density constant ≈ 2.3×10¹⁷ kg/m³.",
            "Binding energy: B = [Zm_p + Nm_n - M_nuc]c². B/A peaks at Fe-56 (~8.8 MeV/nucleon). Curve explains fusion (light) and fission (heavy).",
            "Radioactivity: α (He nucleus), β⁻ (e⁻), β⁺ (e⁺), γ (photon). Decay law: N = N₀e^{-λt}. Half-life: T½ = ln2/λ. Activity: A = λN.",
            "Nuclear reactions: Q = (initial mass - final mass)c². Fission: heavy nucleus splits. Fusion: light nuclei combine. Sun: p-p chain.",
        ],
        "formulas": [
            "R = R₀A¹ᐟ³",
            "B = Δm c²",
            "N = N₀e^{-λt}",
            "T½ = ln2/λ",
            "Q = Δm c²",
        ],
        "diagrams": [
            "Binding energy per nucleon vs mass number curve showing Fe-56 peak.",
            "Radioactive decay: exponential curve, half-life concept.",
        ],
        "pyqTraps": [
            "β⁻ increases Z by 1 (n→p+e⁻+ν̄); β⁺ decreases Z by 1 (p→n+e⁺+ν); γ does not change Z or A.",
            "In nuclear reactions, total mass-energy is conserved but mass alone is not — Q value accounts for difference.",
        ],
        "revisionRules": [
            "Memorise decay laws and half-life relationship T½ = ln2/λ.",
            "Classify nuclear reactions by Q: exothermic (Q>0) releases energy, endothermic (Q<0) requires input.",
        ],
    },
    "phys_ch29": {
        "overview": "Semiconductor Electronics covers p-n junctions, diodes, transistors, logic gates, and applications.",
        "keyFacts": [
            "Intrinsic semiconductor: n_i = p_i. Doping: n-type (donor, electrons majority), p-type (acceptor, holes majority).",
            "p-n junction: depletion region, built-in potential V_bi. Forward bias: narrows depletion, current flows. Reverse bias: widens depletion, small leakage.",
            "Diode: I = I₀(e^{qV/kT} - 1). Zener breakdown (V < 5V, heavy doping, quantum tunnelling). Avalanche breakdown (V > 5V, impact ionisation).",
            "Transistors: BJT (current-controlled) and FET (voltage-controlled). Logic gates: NOT, AND, OR, NAND, NOR, XOR. Universal gates: NAND, NOR.",
        ],
        "formulas": [
            "I = I₀(e^{qV/kT} - 1)",
            "n_i² = np (mass action)",
            "V_bi = (kT/q) ln(N_A N_D / n_i²)",
        ],
        "diagrams": [
            "p-n junction energy band diagram: equilibrium, forward bias, reverse bias.",
            "Logic gate symbols and truth tables for all seven basic gates.",
        ],
        "pyqTraps": [
            "Zener breakdown (V < 5V) is quantum tunnelling; Avalanche breakdown (V > 5V) is impact ionisation — temperature coefficients have OPPOSITE signs.",
            "In BJT, base is thin and lightly doped; collector is largest. Emitter is heavily doped. Arrow on emitter points OUT for NPN, IN for PNP.",
        ],
        "revisionRules": [
            "Memorise truth tables for NAND, NOR (universal) and know how to implement NOT, AND, OR using only NAND/NOR.",
            "Distinguish avalanche and Zener breakdown by voltage range and temperature coefficient.",
        ],
    },
}

# Chemistry chapters content
CHEMISTRY_CONTENT = {
    "chem_ch3": {
        "overview": "Classification of Elements and Periodicity in Properties covers the periodic table, periodic trends, and the basis of periodicity.",
        "keyFacts": [
            "Modern periodic law: properties are periodic function of atomic number. Periods = 7, Groups = 18. s, p, d, f blocks based on valence electrons.",
            "Atomic radius decreases across period (increasing Z_eff), increases down group (new shell). Ionic radius: cations smaller, anions larger than parent atom.",
            "Ionisation enthalpy: increases across period (higher Z_eff), decreases down group (larger size, shielding). IE₁ < IE₂ < IE₃.",
            "Electronegativity (Pauling): increases across period, decreases down group. F = 4.0 (highest). Electron gain enthalpy: most negative for halogens.",
        ],
        "formulas": [],
        "diagrams": [
            "Periodic table with s, p, d, f blocks highlighted and trends arrows (radius ↓ across, ↑ down; IE ↑ across, ↓ down).",
            "Graph of IE vs atomic number showing periodicity and drops at group 2→13, 15→16 due to sub-shell stability.",
        ],
        "pyqTraps": [
            "Noble gases have POSITIVE electron gain enthalpy (unstable anion) — exception to 'more negative across period'.",
            "IE of group 13 (B, Al) is lower than group 2 (Be, Mg) due to removal of p¹ vs s² electron — common trap.",
        ],
        "revisionRules": [
            "Memorise trends for radius, IE, EA, electronegativity with direction arrows.",
            "Know the anomalous trends: group 2>13, 15>16 IE drops; O<S EA less negative due to repulsion.",
        ],
    },
    "chem_ch4": {
        "overview": "Chemical Bonding and Molecular Structure covers ionic/covalent bonds, VSEPR, hybridization, MO theory, and hydrogen bonding.",
        "keyFacts": [
            "Kossel-Lewis: octet rule. Ionic bond: electron transfer, lattice energy (Born-Haber cycle). Covalent: electron sharing, bond order, polarity.",
            "VSEPR: electron pairs repel to minimise repulsion. Shapes: linear (2), trigonal planar (3), tetrahedral (4), trigonal bipyramidal (5), octahedral (6). Lone pairs compress angles.",
            "Hybridisation: sp (linear, 180°), sp² (trigonal planar, 120°), sp³ (tetrahedral, 109.5°), sp³d, sp³d². MO theory: bonding/antibonding orbitals, bond order = ½(N_b - N_ab).",
            "Hydrogen bonding: intermolecular (H₂O, HF) and intramolecular (o-nitrophenol). Affects boiling point, solubility, density anomaly of water.",
        ],
        "formulas": [
            "Bond order = ½(N_b - N_ab)",
            "Formal charge = valence - nonbonding - ½(bonding)",
        ],
        "diagrams": [
            "VSEPR shape chart: 2-6 electron domains with 0-3 lone pairs.",
            "MO diagrams for H₂, He₂, N₂, O₂, F₂ showing σ, π, σ*, π* filling.",
        ],
        "pyqTraps": [
            "O₂ is PARAMAGNETIC (two unpaired electrons in π* orbitals) — MO theory predicts this, Lewis structure does not.",
            "Hybridisation of central atom is determined by STERIC NUMBER (bonds + lone pairs), not just number of bonds.",
        ],
        "revisionRules": [
            "Draw VSEPR shapes for steric numbers 2-6 with all lone pair variations.",
            "Memorise MO filling order: σ2s < σ*2s < σ2p < π2p < π*2p < σ*2p (for O₂ onwards).",
        ],
    },
    "chem_ch5": {
        "overview": "States of Matter covers gas laws, ideal vs real gases, liquefaction, liquid state, and solid state basics.",
        "keyFacts": [
            "Gas laws: Boyle (P∝1/V), Charles (V∝T), Gay-Lussac (P∝T), Avogadro (V∝n). Combined: PV = nRT.",
            "Real gases: compressibility factor Z = PV/nRT. van der Waals: (P + an²/V²)(V - nb) = nRT. a = intermolecular attraction, b = molecular volume.",
            "Critical constants: T_c, P_c, V_c. Boyle temperature: T_B = a/Rb. Liquefaction requires T < T_c. Critical point: meniscus disappears.",
            "Liquid state: vapour pressure, surface tension, viscosity. Solid state: crystalline (ordered) vs amorphous. Bravais lattices, crystal systems.",
        ],
        "formulas": [
            "PV = nRT",
            "Z = PV/nRT",
            "(P + an²/V²)(V - nb) = nRT",
            "T_c = 8a/27Rb, P_c = a/27b², V_c = 3b",
        ],
        "diagrams": [
            "Isotherms of real gas showing critical point and van der Waals loop.",
            "Phase diagram (P-T) showing triple point, critical point, sublimation/fusion/vaporisation curves.",
        ],
        "pyqTraps": [
            "At Boyle temperature, Z = 1 over a wide pressure range — gas behaves ideally.",
            "Critical temperature is the HIGHEST temperature at which a gas can be liquefied by pressure alone.",
        ],
        "revisionRules": [
            "Derive critical constants from van der Waals equation (dP/dV = 0, d²P/dV² = 0 at critical point).",
            "Know the difference between crystalline and amorphous solids: sharp vs gradual melting, anisotropic vs isotropic.",
        ],
    },
    "chem_ch6": {
        "overview": "Thermodynamics covers laws of thermodynamics, enthalpy, entropy, Gibbs energy, and spontaneity criteria.",
        "keyFacts": [
            "System types: open, closed, isolated. State functions: U, H, S, G. Path functions: q, w. First law: ΔU = q + w (IUPAC: w = -PΔV).",
            "Enthalpy: H = U + PV. ΔH = q_p. Standard enthalpies: formation, combustion, neutralisation, atomisation, lattice energy (Born-Haber).",
            "Entropy: S = k ln W. ΔS = q_rev/T. Second law: ΔS_universe ≥ 0. Third law: S(perfect crystal, 0 K) = 0.",
            "Gibbs energy: G = H - TS. ΔG = ΔH - TΔS. Spontaneity: ΔG < 0. ΔG° = -RT ln K. ΔG = ΔG° + RT ln Q.",
        ],
        "formulas": [
            "ΔU = q + w",
            "ΔH = ΔU + Δ(PV)",
            "ΔS = q_rev/T",
            "ΔG = ΔH - TΔS",
            "ΔG° = -RT ln K",
        ],
        "diagrams": [
            "Born-Haber cycle for NaCl lattice energy.",
            "ΔG vs T for endothermic/exothermic reactions showing spontaneity change.",
        ],
        "pyqTraps": [
            "q and w are NOT state functions — their values depend on path. ΔU, ΔH, ΔS, ΔG ARE state functions.",
            "For a spontaneous process, ΔS_system CAN be negative if ΔS_surroundings is sufficiently positive (ΔS_universe > 0).",
        ],
        "revisionRules": [
            "Memorise sign conventions: heat absorbed +ve, work done BY system -ve (IUPAC).",
            "Know the four spontaneity cases from ΔH and ΔS signs at different temperatures.",
        ],
    },
    "chem_ch7": {
        "overview": "Equilibrium covers chemical equilibrium, law of mass action, Le Chatelier's principle, ionic equilibrium, and buffer solutions.",
        "keyFacts": [
            "Dynamic equilibrium: rate forward = rate reverse. Law of mass action: K_c = [C]^c[D]^d / [A]^a[B]^b. K_p = K_c(RT)^(Δn).",
            "Le Chatelier: increase concentration → shifts to consume it. Increase P → shifts to fewer gas moles. Increase T → shifts in endothermic direction.",
            "Ionic equilibrium: weak acid/base dissociation. Ostwald's dilution law: K_a = cα²/(1-α) ≈ cα². pH = -log[H⁺]. Buffer: weak acid + salt of conjugate base.",
            "Henderson-Hasselbalch: pH = pK_a + log([salt]/[acid]). Solubility product K_sp. Common ion effect reduces solubility.",
        ],
        "formulas": [
            "K_c = [C]^c[D]^d / [A]^a[B]^b",
            "K_p = K_c(RT)^(Δn)",
            "pH = -log[H⁺]",
            "pH = pK_a + log([salt]/[acid])",
            "K_sp = [A⁺]^x[B⁻]^y",
        ],
        "diagrams": [
            "Le Chatelier effects on Haber process (N₂ + 3H₂ ⇌ 2NH₃): P↑, T↓ favour forward.",
            "Buffer action: adding acid/base shifts equilibrium slightly, pH changes minimally.",
        ],
        "pyqTraps": [
            "K_c is concentration-based; K_p is partial pressure-based. They are related by K_p = K_c(RT)^(Δn) where Δn = moles gas products - reactants.",
            "Adding inert gas at CONSTANT VOLUME does NOT shift equilibrium (partial pressures unchanged). At constant P, shifts to more moles.",
        ],
        "revisionRules": [
            "Apply Le Chatelier systematically: identify stress (concentration, P, T), direction of shift, effect on K.",
            "Buffer capacity is maximum when [acid] = [salt] (pH = pK_a).",
        ],
    },
    "chem_ch8": {
        "overview": "Redox Reactions covers oxidation numbers, balancing redox reactions, electrochemical series, and applications.",
        "keyFacts": [
            "Oxidation = loss of electrons (OIL RIG). Oxidation number rules: O=-2 (except peroxides -1, OF₂ +2), H=+1 (except hydrides -1), Group 1=+1, Group 2=+2.",
            "Balancing: ion-electron (half-reaction) method in acidic/basic medium. Equalise electrons, combine. Oxidation number method: total increase = total decrease.",
            "Electrochemical series: standard reduction potentials. Stronger oxidising agent has higher E° (more positive). Displacement reactions feasible if E°_cathode > E°_anode.",
            "Applications: batteries (primary: dry cell, Hg cell; secondary: lead-acid, Ni-Cd, Li-ion), fuel cells (H₂-O₂), corrosion (electrochemical rusting).",
        ],
        "formulas": [
            "E°_cell = E°_cathode - E°_anode",
            "ΔG° = -nFE°_cell",
        ],
        "diagrams": [
            "Electrochemical series table with E° values and spontaneity direction.",
            "Daniel cell: Zn|Zn²⁺||Cu²⁺|Cu, anode oxidation, cathode reduction.",
        ],
        "pyqTraps": [
            "In redox balancing, H₂O balances O, H⁺ (acidic) or OH⁻ (basic) balances H. Final check: atoms AND charge balanced.",
            "E°_cell = E°_cathode - E°_anode (both as REDUCTION potentials). Do NOT use oxidation potential for one.",
        ],
        "revisionRules": [
            "Practise ion-electron method for acidic and basic medium separately.",
            "Memorise common E° values: Li/Li⁺ -3.05, Zn/Zn²⁺ -0.76, Fe/Fe²⁺ -0.44, H⁺/H₂ 0.00, Cu/Cu²⁺ +0.34, Ag/Ag⁺ +0.80, F₂/F⁻ +2.87.",
        ],
    },
    "chem_ch9": {
        "overview": "Hydrogen covers isotopes, preparation, properties, hydrides, water, hydrogen peroxide, and heavy water.",
        "keyFacts": [
            "Isotopes: protium (¹H, 99.98%), deuterium (²H or D, 0.015%), tritium (³H or T, radioactive). D₂O = heavy water (moderator in nuclear reactors).",
            "Preparation: Zn + dil. H₂SO₄, electrolysis of water, reaction of metals with steam. Properties: H₂ is colourless, odourless, flammable (explosive with O₂/air).",
            "Hydrides: ionic (saline, e.g., NaH), covalent (molecular, e.g., CH₄, NH₃), metallic (interstitial, e.g., TiH₂). Water: universal solvent, H-bonding, density anomaly at 4°C.",
            "H₂O₂: structure H-O-O-H (non-planar, skew). Uses: bleaching, antiseptic, rocket propellant. Decomposes: 2H₂O₂ → 2H₂O + O₂ (catalysed by MnO₂, light).",
        ],
        "formulas": [],
        "diagrams": [
            "H₂O₂ structure: dihedral angle ~111° in gas phase, ~90° in solid (H-bonding).",
            "Heavy water applications: moderator, tracer in reaction mechanisms.",
        ],
        "pyqTraps": [
            "H₂O₂ is a BETTER oxidising agent in acidic medium (E° = +1.77 V) than basic; it can also act as reducing agent with strong oxidisers.",
            "Heavy water has HIGHER boiling point (101.4°C) and melting point (3.8°C) than normal water due to stronger H-bonding.",
        ],
        "revisionRules": [
            "Classify hydrides: ionic (Group 1,2), covalent (p-block), metallic (d-block).",
            "Know H₂O₂ reactions: with KMnO₄ (oxidising), with KI (reducing to I₂), with PbS (oxidising to PbSO₄).",
        ],
    },
    "chem_ch10": {
        "overview": "s-Block Elements covers Group 1 (alkali metals) and Group 2 (alkaline earth metals) — properties, compounds, and biological importance.",
        "keyFacts": [
            "Group 1: ns¹ configuration. Low IE, low density, soft, silvery. Reactivity increases down group. Compounds: oxides (M₂O, M₂O₂, MO₂), hydroxides (strong bases), halides, carbonates (stable except Li).",
            "Group 2: ns². Higher IE, harder, higher melting points. Be shows anomalous behaviour (diagonal relationship with Al). Compounds: oxides MO, hydroxides M(OH)₂ (solubility increases down), carbonates (decompose on heating).",
            "Biological importance: Na⁺/K⁺ in nerve impulse, fluid balance. Mg²⁺ in chlorophyll. Ca²⁺ in bones, muscle contraction, blood clotting.",
            "Diagonal relationship: Li-Mg, Be-Al (similar charge density, electronegativity). Anomalous behaviour of Li and Be due to small size, high charge density.",
        ],
        "formulas": [],
        "diagrams": [
            "Trends in Group 1/2: IE, atomic radius, reactivity, hydration enthalpy.",
            "Diagonal relationship Li-Mg: similar charge density, covalent character, nitrides formation.",
        ],
        "pyqTraps": [
            "Li is the only Group 1 metal forming nitride (Li₃N) directly; also forms monoxide (Li₂O) not peroxide/superoxide.",
            "Solubility of Group 2 hydroxides INCREASES down group; carbonates/sulphates DECREASE — opposite trends.",
        ],
        "revisionRules": [
            "Memorise diagonal relationship pairs and their shared properties.",
            "Know the trend reversal: thermal stability of carbonates increases down Group 1, decreases down Group 2.",
        ],
    },
    "chem_ch11": {
        "overview": "p-Block Elements (Groups 13-14) covers B, Al, Ga, In, Tl and C, Si, Ge, Sn, Pb — properties, compounds, and anomalous behaviour.",
        "keyFacts": [
            "Group 13: ns²np¹. B is non-metal (electron deficient, forms 3c-2e bonds in B₂H₆). Al is metal, amphoteric oxide. +3 oxidation state common; +1 stability increases down (Inert pair effect).",
            "Group 14: ns²np². C (non-metal, catenation, allotropes: diamond, graphite, fullerenes). Si, Ge (metalloids). Sn, Pb (metals). +4 stability decreases down, +2 increases (Inert pair effect: Pb²⁺ > Pb⁴⁺).",
            "Important compounds: borax (Na₂B₄O₇·10H₂O), boric acid (weak Lewis acid), alumina (Al₂O₃, amphoteric), silica (SiO₂, network solid), silicones (R₂SiO)n, CO/CO₂, SiO₂ vs CO₂ structure difference.",
            "Allotropes: diamond (sp³, hard), graphite (sp², layers, lubricant), fullerenes (C₆₀). SiO₂: giant covalent network; CO₂: molecular gas (pπ-pπ bonding in C=O, not possible for Si=O).",
        ],
        "formulas": [],
        "diagrams": [
            "B₂H₆ structure: two 3c-2e banana bonds bridging hydrogens.",
            "Diamond vs graphite structure and properties comparison.",
        ],
        "pyqTraps": [
            "B₂H₆ has 3c-2e bonds (banana bonds) — NOT conventional 2c-2e bonds. Total 12 valence electrons, 8 in terminal B-H, 4 in bridging.",
            "PbO₂ is oxidising agent (Pb⁴⁺ → Pb²⁺); PbO is stable. Inert pair effect: +2 oxidation state becomes more stable than +4 down Group 14.",
        ],
        "revisionRules": [
            "Memorise Inert pair effect: ns² electrons reluctant to participate in bonding for heavier p-block elements.",
            "Compare SiO₂ (network solid, high mp) vs CO₂ (molecular gas) — structural difference due to pπ-pπ bonding ability.",
        ],
    },
    "chem_ch12": {
        "overview": "Organic Chemistry — Some Basic Principles and Techniques covers classification, nomenclature, isomerism, purification, and qualitative/quantitative analysis.",
        "keyFacts": [
            "Classification: acyclic/open chain, cyclic/closed chain (alicyclic, aromatic). Functional groups determine properties. Homologous series: CH₂ difference, same functional group, graded properties.",
            "IUPAC nomenclature: longest chain, lowest locants, alphabetical substituents, suffix for functional group priority. Isomerism: structural (chain, position, functional, metamerism, tautomerism) and stereoisomerism (geometrical, optical).",
            "Purification: sublimation, crystallisation, distillation (simple, fractional, steam, vacuum), chromatography (TLC, column, GC, HPLC). Qualitative analysis: detection of N, S, halogens (Lassaigne's test).",
            "Quantitative analysis: C, H by combustion; N by Dumas/Kjeldahl; halogens by Carius; S by Carius; P by Carius; O by difference.",
        ],
        "formulas": [],
        "diagrams": [
            "Isomerism classification flowchart: structural vs stereo, and sub-types.",
            "Chromatography principle: stationary vs mobile phase, R_f = distance moved by spot / distance moved by solvent.",
        ],
        "pyqTraps": [
            "Tautomerism involves migration of H with shift of double bond (keto-enol); it is a dynamic equilibrium, not a static isomer.",
            "Lassaigne's test: Na fusion converts N,S,halogens to NaCN, Na₂S, NaX which are then detected. Nitrogen detection requires FeSO₄ + FeCl₃ (Prussian blue).",
        ],
        "revisionRules": [
            "Practise IUPAC naming for complex polyfunctional compounds using priority order: COOH > SO₃H > COOR > COCl > CONH₂ > CN > CHO > CO > OH > NH₂ > alkene > alkyne > halide.",
            "Distinguish constitutional isomers (different connectivity) from stereoisomers (same connectivity, different spatial arrangement).",
        ],
    },
    "chem_ch13": {
        "overview": "Hydrocarbons covers alkanes, alkenes, alkynes, and aromatic hydrocarbons — preparation, properties, and reactions.",
        "keyFacts": [
            "Alkanes: CₙH₂ₙ₊₂. Preparation: Wurtz, Kolbe's electrolysis, decarboxylation, reduction. Reactions: free radical halogenation (selectivity 3°>2°>1°), combustion, cracking, isomerisation, aromatisation.",
            "Alkenes: CₙH₂ₙ. Preparation: dehydration of alcohols, dehydrohalogenation, vicinal dihalides. Reactions: electrophilic addition (Markovnikov), anti-Markovnikov (peroxide effect), ozonolysis, polymerisation.",
            "Alkynes: CₙH₂ₙ₋₂. Acidic H (terminal alkynes). Reactions: addition (H₂, HX, X₂, H₂O), ozonolysis, polymerisation. Aromatic: benzene, electrophilic aromatic substitution (nitration, halogenation, Friedel-Crafts).",
            "Directing effects: OH, NH₂, NHR, NR₂, OR, R (ortho/para directing, activating); NO₂, COOH, SO₃H, CHO, CN (meta directing, deactivating). Halogens: ortho/para directing but deactivating.",
        ],
        "formulas": [],
        "diagrams": [
            "Electrophilic aromatic substitution mechanism: arenium ion intermediate (sigma complex).",
            "Ozonolysis of alkene: cleavage at double bond giving carbonyl compounds (reductive: Zn/H₂O; oxidative: H₂O₂).",
        ],
        "pyqTraps": [
            "Markovnikov rule: H adds to carbon with MORE hydrogens. Anti-Markovnikov (peroxide effect) ONLY for HBr, not HCl or HI.",
            "Halogens are ortho/para directing BUT deactivating (electron withdrawal by -I > donation by +R). This is a classic contradiction trap.",
        ],
        "revisionRules": [
            "Memorise directing effects table: activating vs deactivating, ortho/para vs meta.",
            "Practise ozonolysis products for cyclic/acyclic alkenes and alkynes.",
        ],
    },
    "chem_ch14": {
        "overview": "Environmental Chemistry covers air, water, soil pollution, green chemistry, and strategies for pollution control.",
        "keyFacts": [
            "Air pollution: CO, SO₂, NOₓ, hydrocarbons, particulates. Effects: smog (classical vs photochemical), acid rain (SO₂, NOₓ → H₂SO₄, HNO₃), ozone depletion (CFCs → Cl·), greenhouse effect (CO₂, CH₄, N₂O, CFCs).",
            "Water pollution: BOD, COD, DO. Eutrophication: excess nutrients → algal bloom → oxygen depletion. Drinking water standards: pH, hardness, fluoride, arsenic, lead.",
            "Soil pollution: pesticides, industrial waste, heavy metals. Green chemistry: 12 principles (atom economy, less hazardous synthesis, safer solvents, design for degradation, etc.).",
            "Ozone layer: Chapman cycle (O₂ + hν → 2O·, O· + O₂ → O₃). CFCs release Cl· which catalytically destroys O₃. Montreal Protocol phased out CFCs.",
        ],
        "formulas": [],
        "diagrams": [
            "Chapman cycle for ozone formation and destruction.",
            "Photochemical smog mechanism: NO₂ + hν → NO + O·, O· + O₂ → O₃, O₃ + NO → NO₂ + O₂.",
        ],
        "pyqTraps": [
            "BOD (Biochemical Oxygen Demand) measures oxygen needed by bacteria to decompose organic matter — HIGHER BOD = MORE polluted.",
            "CO₂ is NOT a pollutant in clean air context (it's natural), but IS a greenhouse gas — distinction matters in MCQs.",
        ],
        "revisionRules": [
            "Know the 12 principles of green chemistry, especially atom economy, catalysis, and design for degradation.",
            "Memorise major pollutants for air/water/soil and their specific effects.",
        ],
    },
    "chem_ch15": {
        "overview": "Solid State covers crystal lattices, unit cells, packing efficiency, defects, and electrical/magnetic properties.",
        "keyFacts": [
            "Crystalline vs amorphous: long-range order, sharp mp, anisotropic vs isotropic. Unit cell: primitive, body-centred, face-centred, end-centred. 14 Bravais lattices.",
            "Close packing: hcp (ABAB...) and ccp/fcc (ABCABC...). Both 74% packing efficiency. bcc: 68%. Coordination numbers: hcp/ccp = 12, bcc = 8. Tetrahedral voids = 2N, octahedral = N.",
            "Defects: point (Schottky: equal cation/anion vacancies, Frenkel: cation vacancy + interstitial, non-stoichiometric), line, plane. F-centres: anion vacancy trapping electron (colour).",
            "Electrical: conductors (metals, metallic solids), insulators (large band gap), semiconductors (small band gap, intrinsic/extrinsic n-type/p-type). Magnetic: diamagnetic, paramagnetic, ferromagnetic, antiferromagnetic, ferrimagnetic.",
        ],
        "formulas": [],
        "diagrams": [
            "Unit cells: simple cubic, bcc, fcc with atom positions and coordination numbers.",
            "Band theory: conductors (overlap), insulators (large gap), semiconductors (small gap), n-type/p-type Fermi level shift.",
        ],
        "pyqTraps": [
            "Schottky defects DECREASE density (vacancies); Frenkel defects do NOT change density (ion displaced to interstitial).",
            "Number of tetrahedral voids = 2 × number of atoms in close packing; octahedral voids = number of atoms.",
        ],
        "revisionRules": [
            "Memorise packing efficiencies: ccp/hcp 74%, bcc 68%, simple cubic 52%.",
            "Know void positions in fcc: octahedral at body centre + edge centres; tetrahedral at 8 tetrahedral sites.",
        ],
    },
    "chem_ch16": {
        "overview": "Solutions covers concentration terms, colligative properties, Raoult's law, and abnormal molar masses.",
        "keyFacts": [
            "Concentration: molarity (mol/L), molality (mol/kg), mole fraction, mass %, ppm. Molality preferred (temp independent).",
            "Raoult's law: P_A = P°_A x_A (volatile solvent). Ideal solutions: ΔH_mix = 0, ΔV_mix = 0, follow Raoult's law over all compositions. Non-ideal: positive/negative deviation.",
            "Colligative properties (depend on number of solute particles): ΔP/P° = x_B (relative lowering of vapour pressure), ΔT_b = K_b m (boiling point elevation), ΔT_f = K_f m (freezing point depression), π = iCRT (osmotic pressure).",
            "Van't Hoff factor i = observed colligative property / theoretical (no dissociation). i > 1 for dissociation, i < 1 for association. Abnormal molar mass: M_obs = M_theoretical / i.",
        ],
        "formulas": [
            "P_A = P°_A x_A",
            "ΔT_b = i K_b m",
            "ΔT_f = i K_f m",
            "π = i C R T",
            "i = observed / theoretical",
        ],
        "diagrams": [
            "Vapour pressure vs composition for ideal, positive deviation (acetone+CS₂), negative deviation (chloroform+acetone).",
            "Osmotic pressure setup: semipermeable membrane, solvent flow, equilibrium height.",
        ],
        "pyqTraps": [
            "Molality (mol/kg solvent) is temperature independent; molarity (mol/L solution) changes with temperature.",
            "For electrolytes, i = 1 + α(ν - 1) where ν = total ions per formula unit. e.g., NaCl ν=2, CaCl₂ ν=3.",
        ],
        "revisionRules": [
            "Memorise four colligative properties and their formulas with van't Hoff factor i.",
            "Positive deviation: A-B interactions weaker than A-A/B-B (e.g., ethanol+cyclohexane). Negative deviation: A-B stronger (e.g., chloroform+acetone H-bonding).",
        ],
    },
    "chem_ch17": {
        "overview": "Electrochemistry covers electrochemical cells, Nernst equation, conductance, batteries, fuel cells, and corrosion.",
        "keyFacts": [
            "Galvanic cell: spontaneous, chemical → electrical. Electrolytic: non-spontaneous, electrical → chemical. Cell notation: anode | anode electrolyte || cathode electrolyte | cathode.",
            "Nernst equation: E = E° - (RT/nF) ln Q = E° - (0.0591/n) log Q (298 K). E_cell = E_cathode - E_anode (both reduction potentials).",
            "Conductance: κ = 1/ρ (S/m). Molar conductivity: Λ_m = κ/c (S·cm²/mol). Kohlrausch's law: Λ_m° = λ°_+ + λ°_-. Strong electrolytes: Λ_m = Λ_m° - A√c. Weak: Ostwald's dilution law.",
            "Batteries: primary (Leclanché, alkaline, Hg, Ag₂O, Li). Secondary (lead-acid, Ni-Cd, Ni-MH, Li-ion). Fuel cells: H₂-O₂ (2H₂ + O₂ → 2H₂O). Corrosion: electrochemical, prevention (cathodic protection, galvanising, sacrificial anode).",
        ],
        "formulas": [
            "E = E° - (0.0591/n) log Q",
            "Λ_m = κ/c",
            "Λ_m° = λ°_+ + λ°_-",
            "ΔG° = -nFE°_cell",
        ],
        "diagrams": [
            "Daniel cell and its Nernst equation application.",
            "Lead-acid battery: charging (PbSO₄ → Pb/PbO₂) and discharging (Pb/PbO₂ → PbSO₄) reactions.",
        ],
        "pyqTraps": [
            "In Nernst equation, Q = [products]/[reactants] with ACTIVITIES (≈ concentrations for dilute). Pure solids/liquids have activity = 1.",
            "Conductivity κ decreases with dilution; molar conductivity Λ_m INCREASES with dilution (more volume per mole).",
        ],
        "revisionRules": [
            "Apply Nernst equation for concentration cells and non-standard conditions.",
            "Memorise Kohlrausch's law: Λ_m° of strong electrolyte = sum of limiting ionic conductivities.",
        ],
    },
    "chem_ch18": {
        "overview": "Chemical Kinetics covers rate laws, order, molecularity, integrated rate equations, Arrhenius equation, and catalysis.",
        "keyFacts": [
            "Rate law: rate = k[A]^x[B]^y. Order = x+y (experimental, can be fractional/zero/negative). Molecularity = molecules in elementary step (integer, ≤3).",
            "Integrated rate equations: Zero order: [A] = [A]₀ - kt. First order: ln[A]₀/[A] = kt, t½ = ln2/k. Second order: 1/[A] = 1/[A]₀ + kt, t½ = 1/k[A]₀. Pseudo-first order: one reactant in large excess.",
            "Arrhenius: k = A e^{-E_a/RT}. log k = log A - E_a/2.303RT. Temperature coefficient: k_{T+10}/k_T ≈ 2-3. E_a from slope of ln k vs 1/T.",
            "Catalysis: homogeneous (same phase), heterogeneous (different phase). Enzyme catalysis: Michaelis-Menten. Adsorption: physisorption (weak, multi-layer) vs chemisorption (strong, mono-layer).",
        ],
        "formulas": [
            "ln[A]₀/[A] = kt (first order)",
            "t½ = ln2/k (first order)",
            "k = A e^{-E_a/RT}",
            "log k = log A - E_a/2.303RT",
        ],
        "diagrams": [
            "Concentration vs time for zero, first, second order reactions.",
            "Arrhenius plot: ln k vs 1/T (straight line, slope = -E_a/R).",
        ],
        "pyqTraps": [
            "Order is EXPERIMENTAL (from rate law); molecularity is THEORETICAL (from mechanism). Order can be fractional/zero; molecularity is integer 1,2,3.",
            "For first order, t½ is INDEPENDENT of initial concentration. For zero/second order, t½ depends on [A]₀.",
        ],
        "revisionRules": [
            "Memorise integrated rate equations and half-life formulas for orders 0, 1, 2.",
            "Distinguish between Arrhenius pre-exponential factor A (frequency factor) and E_a (activation energy).",
        ],
    },
    "chem_ch19": {
        "overview": "Surface Chemistry covers adsorption, catalysis, colloids, emulsions, and applications.",
        "keyFacts": [
            "Adsorption: physisorption (van der Waals, reversible, low enthalpy ~20-40 kJ/mol, multi-layer, decreases with T) vs chemisorption (chemical bond, irreversible, high enthalpy ~80-240 kJ/mol, mono-layer, increases then decreases with T).",
            "Adsorption isotherms: Freundlich (x/m = kP^{1/n}), Langmuir (monolayer, x/m = k'P/(1+bP)). BET equation for multi-layer (surface area measurement).",
            "Colloids: 1 nm - 1000 nm. Classification: lyophilic (stable, reversible) vs lyophobic (unstable, irreversible). Types: sol, gel, aerosol, foam, emulsion. Tyndall effect, Brownian motion, electrophoresis.",
            "Emulsions: O/W (milk) and W/O (cold cream). Emulsifiers: soaps, detergents, proteins. Demulsification: heating, freezing, centrifugation. Applications: soaps (micelles, CMC), catalysis (heterogeneous), medicine (drug delivery).",
        ],
        "formulas": [
            "x/m = kP^{1/n} (Freundlich)",
            "x/m = k'P/(1+bP) (Langmuir)",
        ],
        "diagrams": [
            "Physisorption vs chemisorption comparison table.",
            "Colloidal classification by dispersed phase and dispersion medium.",
        ],
        "pyqTraps": [
            "Physisorption is EXOTHERMIC but decreases with temperature (Le Chatelier); chemisorption initially increases with T (activation energy) then decreases.",
            "Lyophilic colloids are STABLE (reversible); lyophobic are UNSTABLE (irreversible, coagulate easily).",
        ],
        "revisionRules": [
            "Memorise Freundlich and Langmuir isotherm equations and their applicability conditions.",
            "Know the mechanism of coagulation: Hardy-Schulze rule (coagulating power ∝ charge^6).",
        ],
    },
    "chem_ch20": {
        "overview": "General Principles and Processes of Isolation of Elements covers occurrence, concentration, extraction, and refining of metals.",
        "keyFacts": [
            "Occurrence: native (Au, Pt), oxide ores (haematite Fe₂O₃, bauxite Al₂O₃), sulphide ores (galena PbS, zinc blende ZnS), carbonate ores (limestone CaCO₃).",
            "Concentration: hydraulic washing (gravity), magnetic separation, froth flotation (sulphide ores), leaching (Au/Ag with CN⁻, Al with NaOH).",
            "Extraction: roasting (sulphide → oxide), calcination (carbonate → oxide), smelting (reduction with C/CO), electrolytic reduction (Al, Mg), thermal reduction (Fe, Zn). Ellingham diagram: ΔG° vs T for oxides.",
            "Refining: distillation (low bp: Zn, Hg), liquation (low mp: Sn), electrolytic (Cu, Ag, Au), zone refining (ultra-pure Si, Ge), vapour phase (Ni(CO)₄, TiI₄), chromatographic.",
        ],
        "formulas": [],
        "diagrams": [
            "Ellingham diagram: ΔG° vs T lines for metal oxides — lower line = more stable oxide, better reducing agent.",
            "Blast furnace for Fe extraction: zones (combustion, reduction, slag formation) with reactions.",
        ],
        "pyqTraps": [
            "Ellingham diagram: ANY metal can reduce the oxide of a metal HIGHER on the diagram (more negative ΔG°). Carbon line slopes downward (C + O₂ → CO₂, entropy increases).",
            "Zone refining works for HIGH purity (semiconductors) because impurities concentrate at one end (segregation coefficient < 1).",
        ],
        "revisionRules": [
            "Memorise the sequence: concentration → calcination/roasting → reduction → refining.",
            "Know the extraction method for key metals: Al (Hall-Héroult electrolysis), Fe (blast furnace), Cu (smelting + electrolytic refining), Zn (roasting + electrolysis/distillation).",
        ],
    },
    "chem_ch21": {
        "overview": "p-Block Elements (Groups 15-18) covers N, P, As, Sb, Bi; O, S, Se, Te, Po; halogens; noble gases — properties, compounds, and trends.",
        "keyFacts": [
            "Group 15: ns²np³. N: diatomic N₂ (triple bond, inert), NH₃ (Haber process), HNO₃ (Ostwald process), oxides (N₂O, NO, N₂O₃, NO₂, N₂O₅). P: allotropes (white, red, black), PH₃, PCl₃/PCl₅, oxoacids (H₃PO₄, H₃PO₃).",
            "Group 16: ns²np⁴. O: O₂, O₃ (ozone). S: allotropes (rhombic, monoclinic), H₂S, SO₂, SO₃, H₂SO₄ (Contact process). Oxoacids of S: H₂SO₃, H₂S₂O₃, H₂S₂O₇, H₂SO₄.",
            "Group 17: ns²np⁵. Halogens: F₂ (most reactive), Cl₂, Br₂, I₂. Oxidising power: F₂ > Cl₂ > Br₂ > I₂. Interhalogen compounds (XY, XY₃, XY₅, XY₇). Oxoacids: HOCl, HClO₂, HClO₃, HClO₄ (acid strength increases with O).",
            "Group 18: ns²np⁶. Noble gases: He, Ne, Ar, Kr, Xe, Rn. Inert but Xe forms compounds (XeF₂, XeF₄, XeF₆, XeO₃, XeOF₄). Uses: He (cryogenics), Ar (welding), Ne (lights).",
        ],
        "formulas": [],
        "diagrams": [
            "Oxoacids of N, P, S, Cl structures showing oxidation states.",
            "Trends in Group 15-18: atomic size, IE, electronegativity, oxidising power.",
        ],
        "pyqTraps": [
            "NH₃ is a Lewis BASE (lone pair on N); H₃PO₄ is tribasic, H₃PO₃ is dibasic (one H attached to P), H₃PO₂ is monobasic — basicity ≠ number of H atoms.",
            "Interhalogen XY₇ exists only for IF₇ (largest central atom I, smallest F). ClF₇ does not exist.",
        ],
        "revisionRules": [
            "Memorise oxoacid names and oxidation states: HNO₃ (+5), H₃PO₄ (+5), H₂SO₄ (+6), HClO₄ (+7).",
            "Know the trend: oxidising power of halogens decreases down group; reducing power of hydrogen halides increases.",
        ],
    },
    "chem_ch22": {
        "overview": "d- and f-Block Elements covers transition metals (3d, 4d, 5d) and inner transition elements (lanthanoids, actinoids).",
        "keyFacts": [
            "Transition metals: (n-1)d¹⁻¹⁰ ns⁰⁻². Variable oxidation states (Sc +3 to Mn +7). Complex formation (crystal field theory). Magnetic properties (unpaired electrons). Catalytic activity. Interstitial compounds. Alloys.",
            "Lanthanoids: 4f¹⁻¹⁴ 5d⁰⁻¹ 6s². Lanthanoid contraction: gradual decrease in size (poor shielding of 4f). Consequences: Zr/Hf, Nb/Ta, Mo/W similar sizes. Eu²⁺, Yb²⁺ stable (f⁷, f¹⁴). Uses: misch metal, phosphors.",
            "Actinoids: 5f¹⁻¹⁴ 6d⁰⁻¹ 7s². Radioactive. Wider range of oxidation states (Th +4, U +3 to +6). Actinoid contraction. Comparison: 5f orbitals more extended than 4f → more covalent bonding.",
            "Coordination compounds: Werner's theory. Ligands: monodentate, bidentate (en, ox), polydentate (EDTA). Chelate effect: chelating ligands form more stable complexes. Isomerism: ionisation, hydrate, linkage, coordination, geometrical, optical.",
        ],
        "formulas": [],
        "diagrams": [
            "d-orbital splitting in octahedral (t₂g, e_g), tetrahedral, square planar fields.",
            "Lanthanoid contraction graph: ionic radius vs atomic number.",
        ],
        "pyqTraps": [
            "Lanthanoid contraction makes 4d and 5d elements (Zr/Hf, Nb/Ta) nearly identical in size — chemical separation difficult.",
            "Actinoids show WIDER range of oxidation states than lanthanoids due to 5f orbitals being less core-like (more extended).",
        ],
        "revisionRules": [
            "Memorise lanthanoid contraction and its consequences on 4d/5d element similarity.",
            "Know the CFSE for d¹ to d¹⁰ in octahedral field: t₂gⁿ e_g^m, CFSE = (-0.4n + 0.6m)Δ₀.",
        ],
    },
    "chem_ch23": {
        "overview": "Coordination Compounds covers Werner's theory, nomenclature, isomerism, bonding theories (VBT, CFT), and applications.",
        "keyFacts": [
            "Werner: primary valence (oxidation state), secondary valence (coordination number). Coordination sphere [MLₙ] and ionisation sphere.",
            "Nomenclature: ligands first (alphabetical, prefixes di/tri/tetra, bis/tris/tetrakis for complex ligands), then metal with oxidation state in Roman numerals. Anionic complex ends in -ate.",
            "Isomerism: ionisation (different counter ions), hydrate (water inside/outside sphere), linkage (ambidentate ligands: NO₂⁻/ONO⁻, SCN⁻/NCS⁻), coordination, geometrical (cis/trans, fac/mer), optical (enantiomers, chiral).",
            "Theories: VBT (hybridisation, inner/outer orbital complexes). CFT (d-orbital splitting: octahedral t₂g < e_g, Δ₀; tetrahedral e < t₂, Δ_t = 4/9 Δ₀). Spectrochemical series: I⁻ < Br⁻ < SCN⁻ < Cl⁻ < F⁻ < OH⁻ < H₂O < NH₃ < en < NO₂⁻ < CN⁻ < CO (weak to strong field).",
            "Applications: haemoglobin (Fe²⁺-porphyrin), chlorophyll (Mg-porphyrin), vitamin B₁₂ (Co-corrin), cisplatin (Pt(NH₃)₂Cl₂, anticancer), EDTA (chelation therapy).",
        ],
        "formulas": [
            "CFSE = (-0.4 n_{t2g} + 0.6 n_{eg}) Δ₀",
            "CFSE (tetrahedral) = (-0.6 n_e + 0.4 n_{t2}) Δ_t",
        ],
        "diagrams": [
            "d-orbital splitting in octahedral and tetrahedral fields with electron filling for d¹-d¹⁰.",
            "Geometrical isomerism in [Ma₂b₂], [Ma₃b₃] (fac/mer), and optical isomerism in [M(AA)₃], [M(AA)₂b₂].",
        ],
        "pyqTraps": [
            "Strong field ligands (CN⁻, CO) cause LARGE Δ₀ → low spin complexes for d⁴-d⁷. Weak field (H₂O, F⁻) cause SMALL Δ₀ → high spin.",
            "Chelate effect: chelating ligands form MORE stable complexes due to ENTROPY increase (more free particles released).",
        ],
        "revisionRules": [
            "Memorise spectrochemical series and resulting high/low spin configurations for d⁴-d⁷.",
            "Practise identifying all types of isomerism with examples.",
        ],
    },
    "chem_ch24": {
        "overview": "Haloalkanes and Haloarenes covers preparation, properties, reactions (SN1, SN2), and elimination vs substitution.",
        "keyFacts": [
            "Preparation: from alcohols (HX, PX₃, SOCl₂), hydrocarbons (free radical halogenation, addition to alkenes/alkynes). Haloarenes: electrophilic aromatic substitution (Sandmeyer, Gattermann).",
            "SN1: unimolecular, carbocation intermediate, rate = k[RX], 1st order, racemisation (with inversion/retention), 3° > 2° > 1°. SN2: bimolecular, backside attack, rate = k[RX][Nu⁻], 2nd order, inversion (Walden), 1° > 2° > 3°.",
            "Elimination: E1 (carbocation, Zaitsev product) vs E2 (concerted, anti-periplanar, strong base). Competition: SN1/E1 (weak base/nucleophile, polar protic); SN2/E2 (strong base/nucleophile, polar aprotic).",
            "Haloarenes: less reactive (C-X partial double bond character, resonance). Nucleophilic substitution only under forcing conditions (high T/P, Cu catalyst — Ullmann, or benzyne mechanism with NaNH₂).",
        ],
        "formulas": [],
        "diagrams": [
            "SN1 vs SN2 mechanism comparison: energy profile, stereochemistry, rate law.",
            "Benzyne mechanism for chlorobenzene + NaNH₂: elimination of HX, nucleophilic attack on benzyne.",
        ],
        "pyqTraps": [
            "SN1: racemisation (not complete inversion). SN2: complete INVERSION (Walden inversion). Tertiary halides undergo SN1, NOT SN2 (steric hindrance).",
            "In haloarenes, -I effect of halogen withdraws electrons from ring (deactivating), but +R donates (ortho/para directing). Net: deactivating, ortho/para directing.",
        ],
        "revisionRules": [
            "Memorise SN1/SN2/E1/E2 conditions: substrate, nucleophile/base, solvent, stereochemistry, rate law.",
            "Know the reactivity order: allyl ≈ benzyl > 3° > 2° > 1° > methyl (for SN1, carbocation stability); reverse for SN2.",
        ],
    },
    "chem_ch25": {
        "overview": "Alcohols, Phenols and Ethers covers preparation, properties, acidic nature, and reactions (substitution, elimination, oxidation).",
        "keyFacts": [
            "Alcohols: 1°, 2°, 3°. Preparation: hydration of alkenes, Grignard + carbonyl, reduction of carbonyls. Reactions: dehydration (E1, Zaitsev), oxidation (1° → aldehyde → acid, 2° → ketone, 3° resistant), esterification, Lucas test (ZnCl₂/HCl: 3° immediate, 2° 5-10 min, 1° no reaction).",
            "Phenols: acidic (pKa ~10, more acidic than alcohols due to resonance stabilised phenoxide). Reactions: electrophilic substitution (ortho/para), Kolbe's reaction (salicylic acid), Reimer-Tiemann (salicylaldehyde), Fries rearrangement.",
            "Ethers: R-O-R'. Preparation: Williamson (alkoxide + alkyl halide), dehydration of alcohols. Cleavage: HI/HBr (SN2 for 1°, SN1 for 3°). Anisole undergoes electrophilic substitution.",
            "Distinction: Lucas test (alcohols), ferric chloride (phenols), iodoform test (CH₃CH(OH)R and CH₃COR).",
        ],
        "formulas": [],
        "diagrams": [
            "Lucas test mechanism and time for 1°/2°/3° alcohols.",
            "Phenol resonance structures showing delocalisation of negative charge in phenoxide.",
        ],
        "pyqTraps": [
            "Lucas test: 3° alcohol reacts IMMEDIATELY (turbidity); 2° in 5-10 min; 1° does not react at room temperature.",
            "Phenol is MORE acidic than alcohols (pKa ~10 vs ~16-18) due to resonance stabilisation of phenoxide ion. Electron-withdrawing groups increase acidity; electron-donating decrease.",
        ],
        "revisionRules": [
            "Memorise oxidation products: 1° alcohol → aldehyde (PCC) → acid (KMnO₄/K₂Cr₂O₇); 2° → ketone; 3° resistant.",
            "Phenol ortho/para directing: OH group activates ring via +R effect. Kolbe's reaction: phenoxide + CO₂ → salicylate (ortho).",
        ],
    },
    "chem_ch26": {
        "overview": "Aldehydes, Ketones and Carboxylic Acids covers nucleophilic addition, oxidation-reduction, acidity, and derivatives.",
        "keyFacts": [
            "Nucleophilic addition: >C=O polar, carbon electrophilic. HCN (cyanohydrin), NaHSO₃ (bisulphite), Grignard (alcohols), alcohols (acetals/ketals), NH₂OH (oximes), NH₂NH₂ (hydrazones), semicarbazide. 2,4-DNP test for carbonyls.",
            "Reduction: LiAlH₄ (strong, to alcohols), NaBH₄ (mild, aldehydes/ketones only), Clemmensen (Zn-Hg/HCl, to hydrocarbon), Wolff-Kishner (NH₂NH₂/KOH, to hydrocarbon).",
            "Oxidation: aldehydes easily oxidised (Tollens', Fehling's, Benedict's); ketones resist mild oxidation. Carboxylic acids: pKa ~4-5, stronger than phenols/alcohols. Decarboxylation (Kolbe's electrolysis, Hunsdiecker).",
            "Derivatives: acyl chloride (SOCl₂), anhydride, ester (Fischer), amide. Reactivity: acyl chloride > anhydride > ester > amide. Hydrolysis: acid/base catalysed.",
        ],
        "formulas": [],
        "diagrams": [
            "Nucleophilic addition mechanism: tetrahedral intermediate, protonation.",
            "Aldehyde vs ketone distinction: Tollens' (Ag mirror), Fehling's (red ppt), Benedict's (red ppt).",
        ],
        "pyqTraps": [
            "Fehling's/Benedict's test: aldehydes give RED ppt (Cu₂O); ketones do NOT react (except α-hydroxy ketones).",
            "LiAlH₄ reduces EVERYTHING (acids, esters, amides, nitriles); NaBH₄ reduces ONLY aldehydes and ketones (not acids, esters, amides).",
        ],
        "revisionRules": [
            "Memorise nucleophilic addition reagents and their products: HCN (cyanohydrin), RMgX (alcohol after hydrolysis), NH₂OH (oxime).",
            "Know the distinction tests: Tollens', Fehling's, Benedict's, 2,4-DNP, iodoform (CH₃CO- and CH₃CH(OH)-).",
        ],
    },
    "chem_ch27": {
        "overview": "Amines covers classification, preparation, basicity, reactions (Hofmann degradation, diazotisation), and distinction tests.",
        "keyFacts": [
            "Classification: 1° (RNH₂), 2° (R₂NH), 3° (R₃N), quaternary (R₄N⁺). Basicity: aliphatic amines > NH₃ (electron donation), aromatic amines < NH₃ (resonance delocalisation). Order: 2° > 1° > 3° > NH₃ (in water, due to solvation/steric/hydrogen bonding).",
            "Preparation: reduction of nitro compounds (Sn/HCl, H₂/Pd), ammonolysis of alkyl halides, Gabriel phthalimide (1° only), Hofmann rearrangement (amide → amine with Br₂/NaOH), reduction of nitriles/amides.",
            "Reactions: alkylation (exhaustive methylation → quaternary salt), acylation, carbylamine test (1° amine + CHCl₃/KOH → isocyanide), Hinsberg test (benzenesulphonyl chloride: 1° soluble, 2° insoluble, 3° no reaction).",
            "Diazotisation: ArNH₂ + NaNO₂/HCl (0-5°C) → ArN₂⁺Cl⁻ (diazonium salt). Coupling with phenol/amine → azo dyes. Replacement reactions: Sandmeyer (Cu⁺), Gattermann (Cu/HCl), reduction (H₃PO₂).",
        ],
        "formulas": [],
        "diagrams": [
            "Hinsberg test mechanism: 1° forms soluble sulphonamide, 2° insoluble, 3° no reaction.",
            "Diazotisation and coupling mechanism for azo dye formation.",
        ],
        "pyqTraps": [
            "Basicity order in WATER: 2° > 1° > 3° > NH₃ (not gas phase order 3° > 2° > 1° > NH₃). Reason: solvation of ammonium ions decreases with substitution.",
            "Hinsberg test: 1° amine → soluble sulphonamide (NaOH); 2° → insoluble; 3° → no reaction. Do NOT confuse with carbylamine (isocyanide test for 1° only).",
        ],
        "revisionRules": [
            "Memorise basicity order in aqueous vs gas phase and the reason (solvation vs electron donation).",
            "Practise diazonium salt reactions: Sandmeyer, Gattermann, replacement with H/OH/CN, coupling for azo dyes.",
        ],
    },
    "chem_ch28": {
        "overview": "Biomolecules covers carbohydrates, proteins, enzymes, vitamins, nucleic acids, and hormones.",
        "keyFacts": [
            "Carbohydrates: monosaccharides (glucose, fructose), disaccharides (sucrose, maltose, lactose), polysaccharides (starch, cellulose, glycogen). Glucose: cyclic (α/β pyranose), mutarotation, anomers. Glycosidic linkage.",
            "Proteins: amino acids (α-amino, zwitterion, isoelectric point). Peptide bond (amide linkage). Structure: primary (sequence), secondary (α-helix H-bonds, β-sheet), tertiary (3D folding), quaternary (subunits). Denaturation: loss of 2°/3°/4° structure.",
            "Enzymes: biological catalysts (protein mostly). Specificity (lock-key, induced fit). Factors: pH, T, substrate concentration. Inhibition: competitive (active site), non-competitive (allosteric), uncompetitive. Coenzymes (vitamins).",
            "Nucleic acids: DNA (deoxyribose, A-T, G-C, double helix, anti-parallel), RNA (ribose, A-U, G-C, single-stranded). Replication, transcription, translation. Genetic code (triplet, degenerate, universal). Vitamins: fat-soluble (A,D,E,K) vs water-soluble (B complex, C). Hormones: steroid (lipid-soluble), peptide (water-soluble).",
        ],
        "formulas": [],
        "diagrams": [
            "Glucose cyclic forms (α/β-D-glucopyranose) and mutarotation.",
            "DNA double helix: base pairing (A=T, G≡C), anti-parallel strands, major/minor grooves.",
        ],
        "pyqTraps": [
            "Glycosidic linkage: α-1,4 in maltose/starch, β-1,4 in cellobiose/cellulose — β-linkage cannot be digested by humans (no β-glucosidase).",
            "Denaturation affects 2°/3°/4° structure ONLY; primary structure (peptide bonds) remains intact.",
        ],
        "revisionRules": [
            "Memorise essential amino acids (10), fat-soluble vs water-soluble vitamins.",
            "Distinguish DNA vs RNA: sugar, bases, strandedness, function.",
        ],
    },
    "chem_ch29": {
        "overview": "Polymers covers classification, polymerisation mechanisms, molecular mass, biodegradable polymers, and commercial polymers.",
        "keyFacts": [
            "Classification: natural (proteins, nucleic acids, polysaccharides), synthetic (plastics, fibres, rubbers). By structure: linear, branched, cross-linked. By polymerisation: addition (chain growth), condensation (step growth).",
            "Addition polymerisation: free radical (PE, PP, PS, PVC), cationic, anionic, Ziegler-Natta (stereoregular). Condensation: polyamides (nylon-6,6, nylon-6), polyesters (Dacron/terylene), phenol-formaldehyde (Bakelite), urea-formaldehyde, melamine-formaldehyde.",
            "Molecular mass: number average (M_n), weight average (M_w), polydispersity index (PDI = M_w/M_n ≥ 1). Rubber: natural (cis-polyisoprene), vulcanisation (S cross-links). Synthetic rubbers: neoprene, Buna-N, Buna-S.",
            "Biodegradable: PHBV (poly-β-hydroxybutyrate-co-β-hydroxyvalerate), PLA, PGA. Commercial: LDPE, HDPE, PP, PS, PVC, PET, PMMA, PTFE (Teflon).",
        ],
        "formulas": [],
        "diagrams": [
            "Addition vs condensation polymerisation comparison.",
            "Vulcanisation: sulphur cross-links between polyisoprene chains.",
        ],
        "pyqTraps": [
            "Addition polymers retain all atoms of monomer; condensation polymers lose small molecules (H₂O, NH₃, HCl).",
            "Nylon-6,6 (hexamethylenediamine + adipic acid) vs Nylon-6 (caprolactam ring-opening) — both polyamides, different monomers.",
        ],
        "revisionRules": [
            "Classify common polymers: PE (addition), PET (condensation), Nylon-6,6 (condensation), Teflon (addition).",
            "Know biodegradable examples: PHBV, PLA. Non-biodegradable: PE, PP, PS, PVC, PET.",
        ],
    },
    "chem_ch30": {
        "overview": "Chemistry in Everyday Life covers drugs, food additives, cleansing agents, and their chemical basis.",
        "keyFacts": [
            "Drugs: classification by action (analgesics, antipyretics, antibiotics, antiseptics, disinfectants, antacids, antihistamines, tranquilisers, antifertility). Therapeutic index = toxic dose / effective dose.",
            "Antibiotics: bactericidal (kill) vs bacteriostatic (inhibit). Broad spectrum vs narrow. Resistance: mutation, plasmid transfer. Sulpha drugs (p-aminobenzenesulphonamide) — structural analogues of PABA.",
            "Food additives: preservatives (benzoates, sorbates, nitrites), antioxidants (BHT, BHA), artificial sweeteners (saccharin, aspartame, sucralose), flavours, colours. Cleansing agents: soaps (fatty acid salts, micelle), synthetic detergents (anionic SDS, cationic, non-ionic, zwitterionic).",
            "Soaps don't work in hard water (Ca²⁺/Mg²⁺ form scum). Detergents work in hard water. Builders (phosphates, zeolites) soften water. Biodegradable detergents: straight chain alkylbenzene sulphonates.",
        ],
        "formulas": [],
        "diagrams": [
            "Soap micelle: hydrophobic tails inward, hydrophilic heads outward.",
            "Drug classification flowchart by pharmacological action.",
        ],
        "pyqTraps": [
            "Antiseptics applied to LIVING tissue (skin, wounds); disinfectants applied to NON-LIVING surfaces (floors, instruments).",
            "Soaps fail in hard water due to Ca²⁺/Mg²⁺ precipitation; detergents with sulphonate groups do not precipitate.",
        ],
        "revisionRules": [
            "Memorise drug classes with one example each: analgesic (paracetamol), antibiotic (penicillin), antacid (Mg(OH)₂), antihistamine (cetirizine), tranquiliser (diazepam).",
            "Distinguish narrow spectrum (penicillin G) vs broad spectrum (tetracycline, chloramphenicol) antibiotics.",
        ],
    },
}

# Main function to generate the complete output
def generate_complete_output():
    # Physics entries
    for cid, content in PHYSICS_CONTENT.items():
        print(f"  '{cid}': StudyResourceContent(")
        print(f"    chapterId: '{cid}',")
        print(f"    overview:")
        print(f"        '{content['overview']}',")
        print(f"    keyFacts: [")
        for kf in content['keyFacts']:
            print(f"      '{kf}',")
        print(f"    ],")
        if content['formulas']:
            print(f"    formulas: [")
            for f in content['formulas']:
                print(f"      '{f}',")
            print(f"    ],")
        else:
            print(f"    formulas: [],")
        print(f"    diagrams: [")
        for dg in content['diagrams']:
            print(f"      '{dg}',")
        print(f"    ],")
        print(f"    pyqTraps: [")
        for pt in content['pyqTraps']:
            print(f"      '{pt}',")
        print(f"    ],")
        print(f"    revisionRules: [")
        for rr in content['revisionRules']:
            print(f"      '{rr}',")
        print(f"    ],")
        print(f"  ),")
    
    # Chemistry entries
    for cid, content in CHEMISTRY_CONTENT.items():
        print(f"  '{cid}': StudyResourceContent(")
        print(f"    chapterId: '{cid}',")
        print(f"    overview:")
        print(f"        '{content['overview']}',")
        print(f"    keyFacts: [")
        for kf in content['keyFacts']:
            print(f"      '{kf}',")
        print(f"    ],")
        if content['formulas']:
            print(f"    formulas: [")
            for f in content['formulas']:
                print(f"      '{f}',")
            print(f"    ],")
        else:
            print(f"    formulas: [],")
        print(f"    diagrams: [")
        for dg in content['diagrams']:
            print(f"      '{dg}',")
        print(f"    ],")
        print(f"    pyqTraps: [")
        for pt in content['pyqTraps']:
            print(f"      '{pt}',")
        print(f"    ],")
        print(f"    revisionRules: [")
        for rr in content['revisionRules']:
            print(f"      '{rr}',")
        print(f"    ],")
        print(f"  ),")

if __name__ == "__main__":
    generate_complete_output()