#!/usr/bin/env python3
# coding: utf-8
"""Generate and append Physics/Chemistry study resource content."""

# Physics content for missing chapters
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
            "Timeline of unification: Maxwell (EM) -> Glashow-Salam-Weinberg (electroweak) -> GUT -> string theory.",
        ],
        "pyqTraps": [
            "Gravity is NOT the strongest force - it is the weakest; confusion with its cosmic dominance is a common trap.",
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
            "Range R = (u^2 sin 2theta)/g; maximum height H = (u^2 sin^2 theta)/2g; time of flight T = (2u sin theta)/g.",
            "Uniform circular motion: centripetal acceleration a_c = v^2/r = omega^2r directed toward centre.",
        ],
        "formulas": [
            "R = (u^2 sin 2theta)/g",
            "H = (u^2 sin^2 theta)/2g",
            "T = (2u sin theta)/g",
            "a_c = v^2/r = omega^2r",
        ],
        "diagrams": [
            "Projectile trajectory showing parabolic path, velocity components at different points.",
            "Uniform circular motion: position, velocity (tangential), and acceleration (radial) vectors.",
        ],
        "pyqTraps": [
            "At the highest point of projectile, velocity is horizontal (not zero) and acceleration is g downward.",
            "Centripetal force is NOT a new force - it is the net radial component of existing forces.",
        ],
        "revisionRules": [
            "Derive range, height, and time formulas from component equations - don't just memorise.",
            "Practise vector resolution and relative velocity problems daily.",
        ],
    },
    "phys_ch5": {
        "overview": "Laws of Motion covers Newton's three laws, friction, and dynamics of circular motion - the foundation of classical mechanics.",
        "keyFacts": [
            "First law: inertia - a body remains at rest or uniform motion unless acted upon by net external force.",
            "Second law: F = dp/dt = ma (for constant mass); impulse = Delta p = integral F dt.",
            "Third law: action-reaction pairs act on DIFFERENT bodies, same magnitude, opposite direction, same line.",
            "Friction: static f_s <= mu_s N, kinetic f_k = mu_k N, rolling friction much less than static friction.",
        ],
        "formulas": [
            "F = ma",
            "Impulse = Delta p = F_avg Delta t",
            "f_s <= mu_s N",
            "f_k = mu_k N",
        ],
        "diagrams": [
            "Free-body diagram (FBD) examples: block on incline, Atwood machine, horizontal circular motion with banking.",
            "Friction vs applied force graph showing static (rising) and kinetic (constant) regions.",
        ],
        "pyqTraps": [
            "Action and reaction NEVER cancel - they act on different bodies.",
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
            "Work done by a force: W = F dot s = F s cos theta. Work by variable force: W = integral F dot ds.",
            "Work-energy theorem: W_net = Delta K. Conservative forces: W depends only on endpoints; path independent.",
            "Potential energy: U = -W_conservative. Total mechanical energy E = K + U conserved if only conservative forces act.",
            "Collisions: momentum always conserved; kinetic energy conserved only in elastic collisions. e = relative speed of separation / approach.",
        ],
        "formulas": [
            "W = integral F dot ds",
            "W_net = Delta K",
            "E = K + U",
            "e = v_sep / v_app",
        ],
        "diagrams": [
            "Potential energy curve U(x) showing stable/unstable equilibrium points (min/max of U).",
            "Collision types: perfectly elastic (e=1), partially elastic (0<e<1), perfectly inelastic (e=0).",
        ],
        "pyqTraps": [
            "Work done by centripetal force is zero (force perp displacement) - do not confuse with tension work.",
            "In inelastic collisions, kinetic energy is NOT conserved but momentum IS - option may swap them.",
        ],
        "revisionRules": [
            "Classify forces as conservative/non-conservative before applying energy conservation.",
            "Use coefficient of restitution formula for 1D collisions to find final velocities.",
        ],
    },
    "phys_ch7": {
        "overview": "System of Particles & Rotation covers centre of mass, moment of inertia, angular momentum, and rotational dynamics.",
        "keyFacts": [
            "Centre of mass: r_cm = Sigma m_i r_i / M. Motion of CM follows F_ext = M a_cm regardless of internal forces.",
            "Moment of inertia: I = Sigma m_i r_i^2 (discrete) or integral r^2 dm (continuous). Parallel axis: I = I_cm + Md^2.",
            "Torque: tau = r x F. Angular momentum: L = r x p = I omega (for symmetric body). Conservation of L if tau_ext = 0.",
            "Rolling without slipping: v = R omega, a = R alpha. KE_rolling = 1/2 Mv^2 + 1/2 I omega^2 = 1/2 Mv^2(1 + I/MR^2).",
        ],
        "formulas": [
            "r_cm = Sigma m_i r_i / M",
            "I = Sigma m_i r_i^2",
            "I = I_cm + Md^2 (parallel axis)",
            "tau = r x F = I alpha",
            "L = I omega",
        ],
        "diagrams": [
            "Moment of inertia table for common shapes: ring, disc, sphere, rod (through centre and end).",
            "Rolling on incline: force diagram showing friction direction (up for pure rolling down).",
        ],
        "pyqTraps": [
            "Moment of inertia depends on axis - same object has different I for different axes.",
            "Friction in pure rolling can be UP or DOWN the incline depending on I/MR^2 - not always opposite motion.",
        ],
        "revisionRules": [
            "Memorise I for ring (MR^2), disc (1/2 MR^2), solid sphere (2/5 MR^2), hollow sphere (2/3 MR^2).",
            "Use parallel axis theorem correctly: distance is between axes, not from centre.",
        ],
    },
    "phys_ch8": {
        "overview": "Gravitation covers Newton's universal law, gravitational field and potential, Kepler's laws, and satellite motion.",
        "keyFacts": [
            "Universal law: F = G m1 m2 / r^2. G = 6.67x10^-11 N m^2/kg^2. Force is always attractive, obeys inverse square.",
            "Gravitational field: g = GM/r^2 (field strength); potential: V = -GM/r (zero at infinity).",
            "Kepler's laws: 1) Elliptical orbits with Sun at focus. 2) Equal areas in equal times (angular momentum conservation). 3) T^2 proportional to r^3.",
            "Orbital velocity: v0 = sqrt(GM/r). Escape velocity: v_e = sqrt(2GM/r) = sqrt(2) v0. Time period: T = 2pi sqrt(r^3/GM).",
        ],
        "formulas": [
            "F = G m1 m2 / r^2",
            "g = GM/r^2",
            "V = -GM/r",
            "v0 = sqrt(GM/r)",
            "v_e = sqrt(2GM/r)",
            "T^2 = 4pi^2 r^3/GM",
        ],
        "diagrams": [
            "Gravitational field lines (radial inward) and equipotential surfaces (spherical).",
            "Satellite orbits: circular, elliptical, geostationary (equatorial, T=24h, h approx 36000 km).",
        ],
        "pyqTraps": [
            "Potential is NEGATIVE (bound system); do not write positive values for V.",
            "Kepler's 2nd law implies angular momentum conservation - trap: 'areal velocity is constant' means dA/dt = L/2m.",
        ],
        "revisionRules": [
            "Derive orbital velocity and escape velocity from energy conservation.",
            "Know the relation: v_e = sqrt(2) v0 and T^2 proportional to r^3 for circular orbits.",
        ],
    },
    "phys_ch9": {
        "overview": "Mechanical Properties of Solids introduces stress, strain, elastic moduli, and Hooke's law for deformable bodies.",
        "keyFacts": [
            "Stress = F/A (normal or shear). Strain = Delta L/L (longitudinal), Delta V/V (volumetric), theta (shear).",
            "Hooke's law: stress proportional to strain within elastic limit. Moduli: Young's Y = stress/strain, Bulk B = -V Delta P/Delta V, Shear eta = shear stress/shear strain.",
            "Poisson's ratio: sigma = -lateral strain/longitudinal strain (0 <= sigma <= 0.5). Elastic energy density = 1/2 stress x strain.",
            "Elastic after-effect, fatigue, hysteresis. Breaking stress = ultimate tensile strength.",
        ],
        "formulas": [
            "Y = (F/A) / (Delta L/L) = FL/A Delta L",
            "B = -V Delta P/Delta V",
            "eta = (F/A) / theta",
            "U = 1/2 stress x strain = 1/2 Y (strain)^2",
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
            "Memorise the three moduli and their definitions; know Y for steel (~2x10^11 Pa).",
            "Distinguish stress (cause) from strain (effect) in MCQs.",
        ],
    },
    "phys_ch10": {
        "overview": "Mechanical Properties of Fluids covers pressure, Pascal's law, Archimedes' principle, Bernoulli's theorem, and viscosity.",
        "keyFacts": [
            "Pressure in fluid at depth: P = P0 + rho gh. Pascal's law: pressure change transmitted undiminished in enclosed fluid.",
            "Archimedes' principle: buoyant force = weight of displaced fluid. Floatation: weight = buoyant force.",
            "Bernoulli's equation: P + 1/2 rho v^2 + rho gh = constant along a streamline (ideal, steady, incompressible flow).",
            "Viscosity: eta = (F/A) / (dv/dy). Stokes' law: F_drag = 6pi eta rv (terminal velocity v_t = 2r^2 rho g/9eta). Surface tension: S = F/L.",
        ],
        "formulas": [
            "P = P0 + rho gh",
            "F_b = rho_fluid V_submerged g",
            "P + 1/2 rho v^2 + rho gh = constant",
            "eta = (F/A) / (dv/dy)",
            "F_drag = 6pi eta rv",
            "Excess pressure: bubble 4S/R, droplet 2S/R",
        ],
        "diagrams": [
            "Venturi meter and pitot tube applications of Bernoulli.",
            "Terminal velocity: forces balance (weight = buoyancy + viscous drag).",
        ],
        "pyqTraps": [
            "Bernoulli applies ONLY to ideal, incompressible, steady, non-viscous flow along a streamline.",
            "Excess pressure inside soap bubble is 4S/R (two surfaces), droplet is 2S/R (one surface) - classic factor of 2 trap.",
        ],
        "revisionRules": [
            "Derive Torricelli's law (v = sqrt(2gh)) from Bernoulli for tank with small orifice.",
            "Know when to apply Pascal (hydraulic press) vs Archimedes (floatation) vs Bernoulli (flow).",
        ],
    },
    "phys_ch11": {
        "overview": "Thermal Properties of Matter covers thermal expansion, calorimetry, heat transfer modes, and Newton's law of cooling.",
        "keyFacts": [
            "Linear expansion: Delta L = alpha L Delta T. Area: Delta A = beta A Delta T (beta approx 2alpha). Volume: Delta V = gamma V Delta T (gamma approx 3alpha). Anomalous expansion of water (density max at 4C).",
            "Calorimetry: Q = mc Delta T (no phase change), Q = mL (phase change). Latent heats: L_fusion, L_vaporisation.",
            "Heat transfer: conduction (Fourier's law Q/t = kA Delta T/d), convection (fluid motion), radiation (Stefan-Boltzmann: P = e sigma A T^4).",
            "Newton's law of cooling: dT/dt = -k(T - T0) for small Delta T. Wien's displacement: lambda_max T = b.",
        ],
        "formulas": [
            "Delta L = alpha L Delta T",
            "Delta V = gamma V Delta T",
            "Q = mc Delta T",
            "Q/t = kA Delta T/d",
            "P = e sigma A T^4",
            "dT/dt = -k(T - T0)",
            "lambda_max T = 2.898x10^-3 m K",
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
            "Memorise alpha, beta, gamma relations and water anomaly at 4C.",
            "Distinguish steady-state conduction (Q/t constant) from transient cooling.",
        ],
    },
    "phys_ch12": {
        "overview": "Thermodynamics introduces the laws of thermodynamics, heat engines, refrigerators, and Carnot efficiency.",
        "keyFacts": [
            "Zeroth law: thermal equilibrium is transitive -> defines temperature. First law: Delta U = Q - W (energy conservation).",
            "Second law: Kelvin-Planck (no 100% efficient heat engine) and Clausius (heat cannot flow cold->hot without work).",
            "Processes: isothermal (PV=const), adiabatic (PV^gamma=const), isobaric, isochoric. Work done: W = integral P dV.",
            "Heat engine efficiency: eta = 1 - Q2/Q1 = 1 - T2/T1 (Carnot). Refrigerator COP = Q2/W = T2/(T1-T2).",
        ],
        "formulas": [
            "Delta U = Q - W",
            "PV^gamma = const (adiabatic)",
            "W = integral P dV",
            "eta_Carnot = 1 - T2/T1",
            "COP_ref = T2/(T1 - T2)",
            "COP_hp = T1/(T1 - T2)",
        ],
        "diagrams": [
            "PV diagrams for Carnot cycle (two isotherms + two adiabats) and other cycles.",
            "Energy flow diagram: Q1 from hot reservoir -> W output + Q2 to cold reservoir.",
        ],
        "pyqTraps": [
            "In first law, Q is heat ADDED to system, W is work DONE BY system - sign conventions matter.",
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
            "Pressure from momentum transfer: P = 1/3 rho v_rms^2 = 1/3 (Nm/V) v_rms^2. Combined with PV = nRT -> 1/2 m v_rms^2 = 3/2 kT.",
            "Degrees of freedom: f = 3 (trans) + 2 (rot, linear) or 3 (rot, non-linear) + vibrational (high T). Equipartition: 1/2 kT per quadratic dof.",
            "Specific heats: C_v = f/2 R, C_p = C_v + R, gamma = C_p/C_v. Monoatomic: f=3, gamma=5/3; Diatomic: f=5 (room T), gamma=7/5.",
        ],
        "formulas": [
            "P = 1/3 rho v_rms^2",
            "1/2 m v_rms^2 = 3/2 kT",
            "C_v = f/2 R",
            "C_p = C_v + R",
            "gamma = C_p/C_v",
        ],
        "diagrams": [
            "Maxwell-Boltzmann speed distribution curve showing v_p, v_avg, v_rms.",
            "Degrees of freedom vs temperature showing stepwise activation of rotational and vibrational modes.",
        ],
        "pyqTraps": [
            "v_rms > v_avg > v_mp (most probable speed) - order matters in MCQs.",
            "gamma for diatomic gas is 7/5 ONLY at room temperature; at high T it drops as vibrational modes activate.",
        ],
        "revisionRules": [
            "Derive pressure formula from momentum change in cubic container.",
            "Memorise gamma values: monoatomic 5/3, diatomic 7/5, polyatomic 4/3 (approx).",
        ],
    },
    "phys_ch14": {
        "overview": "Oscillations covers simple harmonic motion (SHM), energy in SHM, damped and forced oscillations, and resonance.",
        "keyFacts": [
            "SHM definition: F = -kx, a = -omega^2 x. Solution: x = A sin(omega t + phi). Period T = 2pi/omega = 2pi sqrt(m/k).",
            "Energy: total E = 1/2 kA^2 = 1/2 mv_max^2. KE = 1/2 k(A^2 - x^2), PE = 1/2 kx^2. Average KE = average PE = 1/4 kA^2.",
            "Spring combinations: series 1/k_eq = Sigma 1/k_i, parallel k_eq = Sigma k_i. Simple pendulum: T = 2pi sqrt(L/g) (small angle).",
            "Damped: amplitude decays exponentially. Forced: resonance when omega_drive approx omega_natural. Quality factor Q = omega0/Delta omega.",
        ],
        "formulas": [
            "x = A sin(omega t + phi)",
            "omega = sqrt(k/m)",
            "T = 2pi sqrt(m/k)",
            "E = 1/2 kA^2",
            "T_pendulum = 2pi sqrt(L/g)",
            "1/k_eq = Sigma 1/k_i (series)",
        ],
        "diagrams": [
            "Phase space diagram (x vs v) showing elliptical trajectory for SHM.",
            "Resonance curve: amplitude vs driving frequency for different damping values.",
        ],
        "pyqTraps": [
            "Pendulum period is independent of mass and amplitude (for small angles) - changing mass does NOT change T.",
            "In forced oscillations, resonance frequency shifts slightly below natural frequency for damped systems.",
        ],
        "revisionRules": [
            "Distinguish between angular frequency omega and frequency f = omega/2pi.",
            "For springs: series reduces stiffness, parallel increases stiffness.",
        ],
    },
    "phys_ch15": {
        "overview": "Waves covers wave equation, superposition, standing waves, Doppler effect, and sound intensity.",
        "keyFacts": [
            "Wave equation: y = A sin(kx - omega t + phi). Wave speed: v = omega/k = f lambda = sqrt(T/mu) for string, sqrt(B/rho) for fluid.",
            "Superposition: y = y1 + y2. Standing waves: y = 2A sin(kx) cos(omega t). Nodes (x=0) and antinodes (max amplitude).",
            "Organ pipes: open both ends f_n = nv/2L (n=1,2,3...); closed one end f_n = nv/4L (n=1,3,5...). End correction: L_eff = L + 0.6r.",
            "Doppler effect: f' = f (v +/- v0)/(v -/+ vs). Sound intensity: I = P/4pi r^2, beta = 10 log10(I/I0) dB.",
        ],
        "formulas": [
            "v = f lambda = sqrt(T/mu)",
            "f_open = nv/2L",
            "f_closed = nv/4L (n odd)",
            "f' = f (v +/- v0)/(v -/+ vs)",
            "beta = 10 log10(I/I0)",
        ],
        "diagrams": [
            "Standing wave patterns for string fixed at both ends and organ pipes (open-open, closed-open).",
            "Doppler effect: source moving toward/away from stationary observer.",
        ],
        "pyqTraps": [
            "Closed pipe only supports ODD harmonics (n=1,3,5...); open pipe supports ALL (n=1,2,3...).",
            "In Doppler formula, signs depend on RELATIVE motion: observer toward source -> +v0 in numerator.",
        ],
        "revisionRules": [
            "Memorise standing wave patterns for n=1,2,3 for both pipe types.",
            "Practise Doppler sign conventions with all four cases (source/observer moving toward/away).",
        ],
    },
    "phys_ch16": {
        "overview": "Electric Charges & Fields introduces Coulomb's law, electric field, Gauss's law, and electric dipoles.",
        "keyFacts": [
            "Coulomb's law: F = k q1 q2 / r^2 (k = 1/4pi epsilon0 = 9x10^9 N m^2/C^2). Force is central, conservative, obeys superposition.",
            "Electric field: E = F/q = kq/r^2 (point charge). Field lines: start on +q, end on -q, density proportional to |E|.",
            "Gauss's law: integral E dot dA = Q_enclosed/epsilon0. Useful for symmetric charge distributions: sphere, infinite line, infinite plane.",
            "Dipole: p = q dot 2a (direction -q to +q). E on axis: 2kp/r^3; equatorial: kp/r^3. Torque tau = p x E, U = -p dot E.",
        ],
        "formulas": [
            "F = k q1 q2 / r^2",
            "E = kq/r^2",
            "integral E dot dA = Q_enc/epsilon0",
            "E_axis = 2kp/r^3",
            "E_eq = kp/r^3",
            "tau = p x E",
            "U = -p dot E",
        ],
        "diagrams": [
            "Gaussian surfaces for sphere (concentric), infinite line (cylindrical), infinite plane (pillbox).",
            "Dipole field lines and equipotential surfaces.",
        ],
        "pyqTraps": [
            "Gauss's law gives TOTAL flux; symmetry is needed to extract E. Without symmetry, integral E dot dA = Q_enc/epsilon0 is true but not useful for finding E.",
            "Electric field INSIDE a conductor in electrostatic equilibrium is ZERO - not just at centre, everywhere inside.",
        ],
        "revisionRules": [
            "Memorise E for infinite line (lambda/2pi epsilon0 r), infinite plane (sigma/2epsilon0), sphere (kQ/r^2 outside, 0 inside).",
            "Practise choosing correct Gaussian surface for each symmetry.",
        ],
    },
    "phys_ch17": {
        "overview": "Electrostatic Potential & Capacitance covers electric potential, equipotential surfaces, capacitors, and dielectrics.",
        "keyFacts": [
            "Potential: V = kq/r (point charge). Potential difference: V_B - V_A = -integral_A^B E dot dl. Equipotential surfaces perpendicular to E-field lines.",
            "Capacitance: C = Q/V. Parallel plate: C = epsilon0 A/d. Series: 1/C_eq = Sigma 1/C_i. Parallel: C_eq = Sigma C_i.",
            "Energy stored: U = 1/2 CV^2 = 1/2 Q^2/C = 1/2 QV. Energy density: u = 1/2 epsilon0 E^2. Force on dielectric: F = 1/2 V^2 dC/dx.",
            "Dielectric: C = K C0. Polarisation P = epsilon0(K-1)E. Displacement D = epsilon0 E + P = epsilon0 K E.",
        ],
        "formulas": [
            "V = kq/r",
            "C = epsilon0 A/d",
            "1/C_eq = Sigma 1/C_i",
            "U = 1/2 CV^2",
            "C = K C0",
        ],
        "diagrams": [
            "Capacitor combinations: series and parallel with charge/voltage distribution.",
            "Dielectric insertion: constant Q (isolated) vs constant V (battery connected) - different energy outcomes.",
        ],
        "pyqTraps": [
            "In series, CHARGE is same on all capacitors; in parallel, VOLTAGE is same. Reverse is a classic trap.",
            "When dielectric inserted with battery connected: V constant -> Q increases, U increases. Isolated: Q constant -> V decreases, U decreases.",
        ],
        "revisionRules": [
            "Derive energy formulas from U = integral V dQ.",
            "Know the difference between isolated and battery-connected capacitor scenarios for dielectric insertion.",
        ],
    },
    "phys_ch18": {
        "overview": "Current Electricity covers Ohm's law, Kirchhoff's laws, cells in series/parallel, Wheatstone bridge, and potentiometer.",
        "keyFacts": [
            "Ohm's law: V = IR. Resistance: R = rho L/A. Temperature coefficient: R_T = R0[1 + alpha(T - T0)].",
            "Kirchhoff's laws: junction rule (Sigma I = 0, charge conservation), loop rule (Sigma V = 0, energy conservation).",
            "Cells: series E_eq = Sigma E_i, r_eq = Sigma r_i. Parallel (identical): E_eq = E, r_eq = r/n. Mixed grouping optimisation.",
            "Wheatstone bridge: balance when P/Q = R/S. Potentiometer: measures emf without drawing current; gradient = V/L.",
        ],
        "formulas": [
            "V = IR",
            "R = rho L/A",
            "R_T = R0[1 + alpha(T - T0)]",
            "P/Q = R/S (Wheatstone balance)",
            "Potentiometer: E = k l (k = V/L)",
        ],
        "diagrams": [
            "Wheatstone bridge circuit with galvanometer at balance point.",
            "Potentiometer circuit: driver cell, wire, test cell, galvanometer, jockey.",
        ],
        "pyqTraps": [
            "Potentiometer measures emf (not terminal voltage) because no current flows through test cell at balance.",
            "In Wheatstone bridge, balance condition is INDEPENDENT of battery emf - only depends on four resistances.",
        ],
        "revisionRules": [
            "Apply Kirchhoff's laws systematically: assign current directions, write junction equations, then loop equations.",
            "For potentiometer, remember: balance length proportional to emf of test cell.",
        ],
    },
    "phys_ch19": {
        "overview": "Moving Charges & Magnetism covers magnetic force on charges/currents, Biot-Savart law, Ampere's law, and moving coil galvanometer.",
        "keyFacts": [
            "Lorentz force: F = q(E + v x B). Magnetic force does NO work (F perp v). Radius: r = mv/qB. Cyclotron frequency: f = qB/2pi m.",
            "Force on current element: dF = I dl x B. Force between parallel wires: F/L = mu0 I1 I2 / 2pi d (attract if same direction).",
            "Biot-Savart: dB = (mu0/4pi) I (dl x r_hat)/r^2. Ampere's law: integral B dot dl = mu0 I_enclosed. Applications: infinite wire, solenoid, toroid.",
            "Solenoid: B = mu0 n I (inside, uniform). Toroid: B = mu0 NI/2pi r. Moving coil galvanometer: torque tau = NIAB sin theta.",
        ],
        "formulas": [
            "F = q(v x B)",
            "r = mv/qB",
            "F/L = mu0 I1 I2 / 2pi d",
            "dB = (mu0/4pi) I (dl x r_hat)/r^2",
            "integral B dot dl = mu0 I_enc",
            "B_solenoid = mu0 n I",
        ],
        "diagrams": [
            "Right-hand rules: thumb = current, fingers = B field (wire); Fleming's left hand rule for force.",
            "Magnetic field lines for solenoid, toroid, and parallel wires.",
        ],
        "pyqTraps": [
            "Magnetic force is ALWAYS perpendicular to velocity -> NO work done, kinetic energy constant.",
            "Ampere's law applies to TOTAL current enclosed; for solenoid, multiply by number of turns per unit length n.",
        ],
        "revisionRules": [
            "Memorise B for infinite wire (mu0 I/2pi r), centre of loop (mu0 I/2R), solenoid (mu0 n I).",
            "Practise Fleming's left-hand rule for motor effect direction.",
        ],
    },
    "phys_ch20": {
        "overview": "Magnetism & Matter covers bar magnets, Earth's magnetism, magnetic materials, and hysteresis.",
        "keyFacts": [
            "Bar magnet equivalent to solenoid. Magnetic moment M = NIA. Field on axis: B = mu0/4pi 2M/r^3. Equatorial: B = mu0/4pi M/r^3.",
            "Earth's magnetism: declination D (magnetic vs true north), inclination I (dip angle), horizontal component H = B cos I.",
            "Magnetic materials: diamagnetic (chi<0, mu<mu0, repelled), paramagnetic (chi>0 small, mu>mu0, weakly attracted), ferromagnetic (chi>>0, mu>>mu0, strongly attracted, hysteresis).",
            "Curie's law: chi = C/T for paramagnets. Curie temperature Tc: ferromagnet -> paramagnet above Tc. Hysteresis loop: retentivity, coercivity.",
        ],
        "formulas": [
            "B_axis = mu0/4pi 2M/r^3",
            "B_eq = mu0/4pi M/r^3",
            "H = B cos I",
            "chi = C/T (Curie's law)",
        ],
        "diagrams": [
            "Earth's magnetic elements: declination, inclination, horizontal/vertical components.",
            "Hysteresis loop M vs H showing saturation, retentivity, coercivity.",
        ],
        "pyqTraps": [
            "Diamagnetic materials have NEGATIVE susceptibility - they are repelled by magnetic fields (e.g., bismuth, superconductors).",
            "Curie's law chi = C/T applies ONLY to paramagnets; ferromagnets do not follow it above Tc (they follow Curie-Weiss law).",
        ],
        "revisionRules": [
            "Classify materials by sign and magnitude of chi and mu.",
            "Know the hysteresis loop parameters: saturation magnetisation, remanence, coercive field.",
        ],
    },
    "phys_ch21": {
        "overview": "Electromagnetic Induction covers Faraday's law, Lenz's law, motional emf, inductance, and AC generators.",
        "keyFacts": [
            "Faraday's law: epsilon = -dPhi/dt. Lenz's law: induced current opposes the change in flux (energy conservation).",
            "Motional emf: epsilon = B l v (rod moving perpendicular to B). Rotating rod: epsilon = 1/2 B omega L^2. Eddy currents: induced circulating currents in bulk conductors.",
            "Self-inductance: Phi = L I, epsilon = -L dI/dt. Energy stored: U = 1/2 L I^2. Mutual inductance: M = Phi21/I1 = Phi12/I2.",
            "AC generator: epsilon = epsilon0 sin omega t, epsilon0 = NBA omega. Transformer: Vs/Vp = Ns/Np = Ip/Is (ideal). Efficiency = P_out/P_in.",
        ],
        "formulas": [
            "epsilon = -dPhi/dt",
            "epsilon = B l v",
            "U = 1/2 L I^2",
            "epsilon0 = NBA omega",
            "Vs/Vp = Ns/Np",
        ],
        "diagrams": [
            "Lenz's law scenarios: magnet approaching/away from loop, current increasing/decreasing in nearby wire.",
            "AC generator: rotating coil in magnetic field, slip rings, output sinusoidal emf.",
        ],
        "pyqTraps": [
            "The minus sign in Faraday's law is Lenz's law - direction of induced current, not magnitude.",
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
            "AC quantities: instantaneous i = i0 sin omega t. RMS: i_rms = i0/sqrt(2). Average over half cycle: i_avg = 2i0/pi.",
            "Phasors: voltage and current represented as rotating vectors. Phase difference phi: V leads I by phi for inductor, lags for capacitor.",
            "Impedance: Z = sqrt(R^2 + (XL - XC)^2), XL = omega L, XC = 1/omega C. Resonance: XL = XC -> omega0 = 1/sqrt(LC), Z_min = R.",
            "Power: P_avg = V_rms I_rms cos phi = I_rms^2 R. Power factor = cos phi. Q factor = omega0 L/R = 1/omega0 CR. Transformer losses: core, copper, flux leakage.",
        ],
        "formulas": [
            "i_rms = i0/sqrt(2)",
            "XL = omega L, XC = 1/omega C",
            "Z = sqrt(R^2 + (XL - XC)^2)",
            "omega0 = 1/sqrt(LC)",
            "P_avg = V_rms I_rms cos phi",
            "Q = omega0 L/R",
        ],
        "diagrams": [
            "Phasor diagrams for R, L, C, RL, RC, RLC circuits.",
            "Resonance curve: current vs frequency for different R values (sharpness increases as R decreases).",
        ],
        "pyqTraps": [
            "At resonance, impedance is MINIMUM (Z = R) and current is MAXIMUM - power factor = 1 (purely resistive).",
            "Capacitive reactance DECREASES with frequency (XC = 1/omega C); inductive reactance INCREASES (XL = omega L).",
        ],
        "revisionRules": [
            "Memorise phase relationships: V leads I by 90 deg in L, V lags I by 90 deg in C.",
            "Quality factor Q = omega0 L/R = voltage across L or C at resonance / applied voltage.",
        ],
    },
    "phys_ch23": {
        "overview": "Electromagnetic Waves covers Maxwell's equations, displacement current, EM spectrum, and wave propagation.",
        "keyFacts": [
            "Maxwell's correction: displacement current Id = epsilon0 dPhi_E/dt. Completes Ampere's law: integral B dot dl = mu0(I + Id).",
            "EM wave: E and B perpendicular to each other and to propagation direction. E = cB, c = 1/sqrt(mu0 epsilon0) = 3x10^8 m/s.",
            "Spectrum (increasing frequency/energy): radio, microwave, infrared, visible, UV, X-ray, gamma. Energy: E = hf = hc/lambda.",
            "Intensity: I = 1/2 epsilon0 E0^2 c = P/A. Radiation pressure: p = I/c (absorbing), 2I/c (reflecting).",
        ],
        "formulas": [
            "c = 1/sqrt(mu0 epsilon0)",
            "E = cB",
            "E = hf = hc/lambda",
            "I = 1/2 epsilon0 E0^2 c",
            "p = I/c (absorb), 2I/c (reflect)",
        ],
        "diagrams": [
            "EM spectrum with wavelength/frequency/energy ranges and typical sources/detectors.",
            "E and B fields in EM wave: in phase, perpendicular, ExB direction = propagation.",
        ],
        "pyqTraps": [
            "Displacement current is NOT a real current of moving charges - it is a time-varying electric field producing magnetic field.",
            "E and B in EM wave are IN PHASE (not 90 deg out of phase) - their magnitudes peak simultaneously.",
        ],
        "revisionRules": [
            "Memorise spectrum order: R M I V U X G (radio, micro, IR, visible, UV, X-ray, gamma).",
            "Know typical wavelengths: visible 400-700 nm, microwave ~cm, X-ray ~Angstrom.",
        ],
    },
    "phys_ch24": {
        "overview": "Ray Optics & Optical Instruments covers reflection, refraction, lenses, mirrors, and optical instruments.",
        "keyFacts": [
            "Mirror formula: 1/v + 1/u = 1/f = 2/R. Magnification: m = -v/u. Sign convention: Cartesian (real is positive).",
            "Refraction: n1 sin i = n2 sin r. Apparent depth = real depth / n. Total internal reflection: i > ic where sin ic = 1/n.",
            "Lens formula: 1/v - 1/u = 1/f. Lens maker's formula: 1/f = (n-1)(1/R1 - 1/R2). Power P = 1/f (dioptre).",
            "Optical instruments: microscope (objective + eyepiece), telescope (objective + eyepiece), angular magnification. Resolving power proportional to lambda/D.",
        ],
        "formulas": [
            "1/v + 1/u = 1/f (mirror)",
            "1/v - 1/u = 1/f (lens)",
            "m = -v/u",
            "n1 sin i = n2 sin r",
            "P = 1/f",
            "M = m_obj x m_eye",
        ],
        "diagrams": [
            "Ray diagrams for mirrors (concave/convex) and lenses (converging/diverging) for all object positions.",
            "Compound microscope and astronomical telescope ray diagrams showing final image at infinity.",
        ],
        "pyqTraps": [
            "Sign convention is CRITICAL: Cartesian (distances measured from pole, +ve in direction of incident light) is standard in NCERT.",
            "Total internal reflection ONLY occurs when light travels from denser to rarer medium (n1 > n2).",
        ],
        "revisionRules": [
            "Draw ray diagrams for ALL cases: mirror (u=infinity, >C, =C, C>u>F, =F, <F) and lens.",
            "Lens combination in contact: P_eq = Sigma P_i, f_eq = 1/Sigma P_i.",
        ],
    },
    "phys_ch25": {
        "overview": "Wave Optics covers interference, diffraction, polarisation, and resolving power.",
        "keyFacts": [
            "Interference: Young's double slit: y = n lambda D/d (bright), y = (n+1/2) lambda D/d (dark). Fringe width beta = lambda D/d. Coherent sources required.",
            "Diffraction: single slit minima at a sin theta = n lambda (n!=0). Central maximum width = 2 lambda D/a. Diffraction limit: theta = 1.22 lambda/D.",
            "Polarisation: transverse waves can be polarised. Malus' law: I = I0 cos^2 theta. Brewster's law: tan ip = n (reflected ray polarised).",
            "Resolving power: Rayleigh criterion theta = 1.22 lambda/D. Doppler effect in light: Delta lambda/lambda = v/c (non-relativistic).",
        ],
        "formulas": [
            "beta = lambda D/d",
            "a sin theta = n lambda (diffraction minima)",
            "I = I0 cos^2 theta (Malus)",
            "tan ip = n (Brewster)",
            "theta = 1.22 lambda/D (Rayleigh)",
        ],
        "diagrams": [
            "Young's double slit interference pattern and single slit diffraction envelope.",
            "Polarisation by reflection at Brewster's angle.",
        ],
        "pyqTraps": [
            "In Young's double slit, fringe width beta proportional to lambda D/d. If slit separation d increases, beta decreases.",
            "Diffraction and interference are different: diffraction is bending around obstacles; interference is superposition of waves.",
        ],
        "revisionRules": [
            "Distinguish interference (superposition from two coherent sources) from diffraction (bending at single aperture).",
            "Brewster's angle: reflected ray is perfectly polarised parallel to interface; tan ip = n2/n1.",
        ],
    },
    "phys_ch26": {
        "overview": "Dual Nature of Radiation & Matter covers photoelectric effect, matter waves, de Broglie hypothesis, and Davisson-Germer experiment.",
        "keyFacts": [
            "Photoelectric effect: E_photon = hf. K_max = hf - phi (work function). Threshold frequency f0 = phi/h. Einstein's equation: K_max = h(f - f0).",
            "Stopping potential: eVs = K_max. Slope of Vs vs f gives h/e. Intensity affects photocurrent, NOT K_max.",
            "de Broglie hypothesis: lambda = h/p = h/sqrt(2mK). Electron microscope uses matter waves for high resolution.",
            "Davisson-Germer: electron diffraction from Ni crystal confirmed lambda = h/p. Bragg's law: 2d sin theta = n lambda.",
        ],
        "formulas": [
            "K_max = hf - phi",
            "eVs = K_max",
            "lambda = h/p = h/sqrt(2mK)",
            "2d sin theta = n lambda",
        ],
        "diagrams": [
            "Photoelectric effect: K_max vs f graph (linear, threshold f0, slope h).",
            "Davisson-Germer setup: electron gun, Ni crystal, detector, polar graph of intensity vs angle.",
        ],
        "pyqTraps": [
            "K_max depends on FREQUENCY (not intensity). Intensity increases NUMBER of photoelectrons (current), not their energy.",
            "Stopping potential measures K_max; it is independent of intensity - increasing intensity does not change Vs.",
        ],
        "revisionRules": [
            "Memorise Einstein's photoelectric equation and its graph: linear, slope h, intercept -phi on energy axis.",
            "de Broglie wavelength decreases with increasing kinetic energy (lambda proportional to 1/sqrt(K)).",
        ],
    },
    "phys_ch27": {
        "overview": "Atoms covers Rutherford scattering, Bohr model, hydrogen spectrum, and X-ray production.",
        "keyFacts": [
            "Rutherford: alpha-scattering showed nucleus (small, dense, positive). Impact parameter b vs scattering angle theta: b proportional to cot(theta/2).",
            "Bohr model: quantised angular momentum mvr = n hbar. Energy levels: En = -13.6/n^2 eV. Radius: rn = n^2 a0 (a0 = 0.53 Angstrom).",
            "Hydrogen spectrum: Lyman (n to 1, UV), Balmer (n to 2, visible), Paschen (n to 3, IR). 1/lambda = R(1/n1^2 - 1/n2^2), R = 1.097x10^7 m^-1.",
            "X-rays: produced by high-energy electrons hitting metal target. Continuous (bremsstrahlung) + characteristic lines (Kalpha, Kbeta). Moseley's law: sqrt(nu) = a(Z - b).",
        ],
        "formulas": [
            "En = -13.6/n^2 eV",
            "rn = n^2 a0",
            "1/lambda = R(1/n1^2 - 1/n2^2)",
            "sqrt(nu) = a(Z - b) (Moseley)",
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
            "Memorise Rydberg formula and series limits: Lyman (infinity to 1), Balmer (infinity to 2), etc.",
            "Moseley's law: Kalpha line frequency proportional to (Z-1)^2; characteristic X-rays depend on atomic number.",
        ],
    },
    "phys_ch28": {
        "overview": "Nuclei covers nuclear structure, radioactivity, nuclear reactions, fission, fusion, and binding energy.",
        "keyFacts": [
            "Nucleus: Z protons, N neutrons, A = Z+N. Radius: R = R0 A^(1/3) (R0 approx 1.2 fm). Density constant approx 2.3x10^17 kg/m^3.",
            "Binding energy: B = [Z mp + N mn - M_nuc]c^2. B/A peaks at Fe-56 (~8.8 MeV/nucleon). Curve explains fusion (light) and fission (heavy).",
            "Radioactivity: alpha (He nucleus), beta- (e-), beta+ (e+), gamma (photon). Decay law: N = N0 e^(-lambda t). Half-life: T1/2 = ln2/lambda. Activity: A = lambda N.",
            "Nuclear reactions: Q = (initial mass - final mass)c^2. Fission: heavy nucleus splits. Fusion: light nuclei combine. Sun: p-p chain.",
        ],
        "formulas": [
            "R = R0 A^(1/3)",
            "B = Delta m c^2",
            "N = N0 e^(-lambda t)",
            "T1/2 = ln2/lambda",
            "Q = Delta m c^2",
        ],
        "diagrams": [
            "Binding energy per nucleon vs mass number curve showing Fe-56 peak.",
            "Radioactive decay: exponential curve, half-life concept.",
        ],
        "pyqTraps": [
            "Beta- increases Z by 1 (n to p + e- + anti-nu_e); beta+ decreases Z by 1 (p to n + e+ + nu_e); gamma does not change Z or A.",
            "In nuclear reactions, total mass-energy is conserved but mass alone is not - Q value accounts for difference.",
        ],
        "revisionRules": [
            "Memorise decay laws and half-life relationship T1/2 = ln2/lambda.",
            "Classify nuclear reactions by Q: exothermic (Q>0) releases energy, endothermic (Q<0) requires input.",
        ],
    },
    "phys_ch29": {
        "overview": "Semiconductor Electronics covers p-n junctions, diodes, transistors, logic gates, and applications.",
        "keyFacts": [
            "Intrinsic semiconductor: ni = pi. Doping: n-type (donor, electrons majority), p-type (acceptor, holes majority).",
            "p-n junction: depletion region, built-in potential Vbi. Forward bias: narrows depletion, current flows. Reverse bias: widens depletion, small leakage.",
            "Diode: I = I0(e^(qV/kT) - 1). Zener breakdown (V < 5V, heavy doping, quantum tunnelling). Avalanche breakdown (V > 5V, impact ionisation).",
            "Transistors: BJT (current-controlled) and FET (voltage-controlled). Logic gates: NOT, AND, OR, NAND, NOR, XOR. Universal gates: NAND, NOR.",
        ],
        "formulas": [
            "I = I0(e^(qV/kT) - 1)",
            "ni^2 = np (mass action)",
            "Vbi = (kT/q) ln(NA ND / ni^2)",
        ],
        "diagrams": [
            "p-n junction energy band diagram: equilibrium, forward bias, reverse bias.",
            "Logic gate symbols and truth tables for all seven basic gates.",
        ],
        "pyqTraps": [
            "Zener breakdown (V < 5V) is quantum tunnelling; Avalanche breakdown (V > 5V) is impact ionisation - temperature coefficients have OPPOSITE signs.",
            "In BJT, base is thin and lightly doped; collector is largest. Emitter is heavily doped. Arrow on emitter points OUT for NPN, IN for PNP.",
        ],
        "revisionRules": [
            "Memorise truth tables for NAND, NOR (universal) and know how to implement NOT, AND, OR using only NAND/NOR.",
            "Distinguish avalanche and Zener breakdown by voltage range and temperature coefficient.",
        ],
    },
}

# Chemistry content for missing chapters
CHEMISTRY_CONTENT = {
    "chem_ch3": {
        "overview": "Classification of Elements and Periodicity in Properties covers the periodic table, periodic trends, and the basis of periodicity.",
        "keyFacts": [
            "Modern periodic law: properties are periodic function of atomic number. Periods = 7, Groups = 18. s, p, d, f blocks based on valence electrons.",
            "Atomic radius decreases across period (increasing Zeff), increases down group (new shell). Ionic radius: cations smaller, anions larger than parent atom.",
            "Ionisation enthalpy: increases across period (higher Zeff), decreases down group (larger size, shielding). IE1 < IE2 < IE3.",
            "Electronegativity (Pauling): increases across period, decreases down group. F = 4.0 (highest). Electron gain enthalpy: most negative for halogens.",
        ],
        "formulas": [],
        "diagrams": [
            "Periodic table with s, p, d, f blocks highlighted and trends arrows (radius decreases across, increases down; IE increases across, decreases down).",
            "Graph of IE vs atomic number showing periodicity and drops at group 2 to 13, 15 to 16 due to sub-shell stability.",
        ],
        "pyqTraps": [
            "Noble gases have POSITIVE electron gain enthalpy (unstable anion) - exception to 'more negative across period'.",
            "IE of group 13 (B, Al) is lower than group 2 (Be, Mg) due to removal of p1 vs s2 electron - common trap.",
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
            "Hybridisation: sp (linear, 180 deg), sp2 (trigonal planar, 120 deg), sp3 (tetrahedral, 109.5 deg), sp3d, sp3d2. MO theory: bonding/antibonding orbitals, bond order = 1/2(Nb - Nab).",
            "Hydrogen bonding: intermolecular (H2O, HF) and intramolecular (o-nitrophenol). Affects boiling point, solubility, density anomaly of water.",
        ],
        "formulas": [
            "Bond order = 1/2(Nb - Nab)",
            "Formal charge = valence - nonbonding - 1/2(bonding)",
        ],
        "diagrams": [
            "VSEPR shape chart: 2-6 electron domains with 0-3 lone pairs.",
            "MO diagrams for H2, He2, N2, O2, F2 showing sigma, pi, sigma*, pi* filling.",
        ],
        "pyqTraps": [
            "O2 is PARAMAGNETIC (two unpaired electrons in pi* orbitals) - MO theory predicts this, Lewis structure does not.",
            "Hybridisation of central atom is determined by STERIC NUMBER (bonds + lone pairs), not just number of bonds.",
        ],
        "revisionRules": [
            "Draw VSEPR shapes for steric numbers 2-6 with all lone pair variations.",
            "Memorise MO filling order: sigma2s < sigma*2s < sigma2p < pi2p < pi*2p < sigma*2p (for O2 onwards).",
        ],
    },
    "chem_ch5": {
        "overview": "States of Matter covers gas laws, ideal vs real gases, liquefaction, liquid state, and solid state basics.",
        "keyFacts": [
            "Gas laws: Boyle (P proportional to 1/V), Charles (V proportional to T), Gay-Lussac (P proportional to T), Avogadro (V proportional to n). Combined: PV = nRT.",
            "Real gases: compressibility factor Z = PV/nRT. van der Waals: (P + an^2/V^2)(V - nb) = nRT. a = intermolecular attraction, b = molecular volume.",
            "Critical constants: Tc, Pc, Vc. Boyle temperature: TB = a/Rb. Liquefaction requires T < Tc. Critical point: meniscus disappears.",
            "Liquid state: vapour pressure, surface tension, viscosity. Solid state: crystalline (ordered) vs amorphous. Bravais lattices, crystal systems.",
        ],
        "formulas": [
            "PV = nRT",
            "Z = PV/nRT",
            "(P + an^2/V^2)(V - nb) = nRT",
            "Tc = 8a/27Rb, Pc = a/27b^2, Vc = 3b",
        ],
        "diagrams": [
            "Isotherms of real gas showing critical point and van der Waals loop.",
            "Phase diagram (P-T) showing triple point, critical point, sublimation/fusion/vaporisation curves.",
        ],
        "pyqTraps": [
            "At Boyle temperature, Z = 1 over a wide pressure range - gas behaves ideally.",
            "Critical temperature is the HIGHEST temperature at which a gas can be liquefied by pressure alone.",
        ],
        "revisionRules": [
            "Derive critical constants from van der Waals equation (dP/dV = 0, d^2P/dV^2 = 0 at critical point).",
            "Know the difference between crystalline and amorphous solids: sharp vs gradual melting, anisotropic vs isotropic.",
        ],
    },
    "chem_ch6": {
        "overview": "Thermodynamics covers laws of thermodynamics, enthalpy, entropy, Gibbs energy, and spontaneity criteria.",
        "keyFacts": [
            "System types: open, closed, isolated. State functions: U, H, S, G. Path functions: q, w. First law: Delta U = q + w (IUPAC: w = -P Delta V).",
            "Enthalpy: H = U + PV. Delta H = q_p. Standard enthalpies: formation, combustion, neutralisation, atomisation, lattice energy (Born-Haber).",
            "Entropy: S = k ln W. Delta S = q_rev/T. Second law: Delta S_universe >= 0. Third law: S(perfect crystal, 0 K) = 0.",
            "Gibbs energy: G = H - TS. Delta G = Delta H - T Delta S. Spontaneity: Delta G < 0. Delta G° = -RT ln K. Delta G = Delta G° + RT ln Q.",
        ],
        "formulas": [
            "Delta U = q + w",
            "Delta H = Delta U + Delta(PV)",
            "Delta S = q_rev/T",
            "Delta G = Delta H - T Delta S",
            "Delta G° = -RT ln K",
        ],
        "diagrams": [
            "Born-Haber cycle for NaCl lattice energy.",
            "Delta G vs T for endothermic/exothermic reactions showing spontaneity change.",
        ],
        "pyqTraps": [
            "q and w are NOT state functions - their values depend on path. Delta U, Delta H, Delta S, Delta G ARE state functions.",
            "For a spontaneous process, Delta S_system CAN be negative if Delta S_surroundings is sufficiently positive (Delta S_universe > 0).",
        ],
        "revisionRules": [
            "Memorise sign conventions: heat absorbed +ve, work done BY system -ve (IUPAC).",
            "Know the four spontaneity cases from Delta H and Delta S signs at different temperatures.",
        ],
    },
    "chem_ch7": {
        "overview": "Equilibrium covers chemical equilibrium, law of mass action, Le Chatelier's principle, ionic equilibrium, and buffer solutions.",
        "keyFacts": [
            "Dynamic equilibrium: rate forward = rate reverse. Law of mass action: Kc = [C]^c[D]^d / [A]^a[B]^b. Kp = Kc(RT)^(Delta n).",
            "Le Chatelier: increase concentration -> shifts to consume it. Increase P -> shifts to fewer gas moles. Increase T -> shifts in endothermic direction.",
            "Ionic equilibrium: weak acid/base dissociation. Ostwald's dilution law: Ka = c alpha^2/(1-alpha) approx c alpha^2. pH = -log[H+]. Buffer: weak acid + salt of conjugate base.",
            "Henderson-Hasselbalch: pH = pKa + log([salt]/[acid]). Solubility product Ksp. Common ion effect reduces solubility.",
        ],
        "formulas": [
            "Kc = [C]^c[D]^d / [A]^a[B]^b",
            "Kp = Kc(RT)^(Delta n)",
            "pH = -log[H+]",
            "pH = pKa + log([salt]/[acid])",
            "Ksp = [A+]^x[B-]^y",
        ],
        "diagrams": [
            "Le Chatelier effects on Haber process (N2 + 3H2 <=> 2NH3): P up, T down favour forward.",
            "Buffer action: adding acid/base shifts equilibrium slightly, pH changes minimally.",
        ],
        "pyqTraps": [
            "Kc is concentration-based; Kp is partial pressure-based. They are related by Kp = Kc(RT)^(Delta n) where Delta n = moles gas products - reactants.",
            "Adding inert gas at CONSTANT VOLUME does NOT shift equilibrium (partial pressures unchanged). At constant P, shifts to more moles.",
        ],
        "revisionRules": [
            "Apply Le Chatelier systematically: identify stress (concentration, P, T), direction of shift, effect on K.",
            "Buffer capacity is maximum when [acid] = [salt] (pH = pKa).",
        ],
    },
    "chem_ch8": {
        "overview": "Redox Reactions covers oxidation numbers, balancing redox reactions, electrochemical series, and applications.",
        "keyFacts": [
            "Oxidation = loss of electrons (OIL RIG). Oxidation number rules: O=-2 (except peroxides -1, OF2 +2), H=+1 (except hydrides -1), Group 1=+1, Group 2=+2.",
            "Balancing: ion-electron (half-reaction) method in acidic/basic medium. Equalise electrons, combine. Oxidation number method: total increase = total decrease.",
            "Electrochemical series: standard reduction potentials. Stronger oxidising agent has higher E° (more positive). Displacement reactions feasible if E°_cathode > E°_anode.",
            "Applications: batteries (primary: dry cell, Hg cell; secondary: lead-acid, Ni-Cd, Li-ion), fuel cells (H2-O2), corrosion (electrochemical rusting).",
        ],
        "formulas": [
            "E°_cell = E°_cathode - E°_anode",
            "Delta G° = -nFE°_cell",
        ],
        "diagrams": [
            "Electrochemical series table with E° values and spontaneity direction.",
            "Daniel cell: Zn|Zn2+||Cu2+|Cu, anode oxidation, cathode reduction.",
        ],
        "pyqTraps": [
            "In redox balancing, H2O balances O, H+ (acidic) or OH- (basic) balances H. Final check: atoms AND charge balanced.",
            "E°_cell = E°_cathode - E°_anode (both as REDUCTION potentials). Do NOT use oxidation potential for one.",
        ],
        "revisionRules": [
            "Practise ion-electron method for acidic and basic medium separately.",
            "Memorise common E° values: Li/Li+ -3.05, Zn/Zn2+ -0.76, Fe/Fe2+ -0.44, H+/H2 0.00, Cu/Cu2+ +0.34, Ag/Ag+ +0.80, F2/F- +2.87.",
        ],
    },
    "chem_ch9": {
        "overview": "Hydrogen covers isotopes, preparation, properties, hydrides, water, hydrogen peroxide, and heavy water.",
        "keyFacts": [
            "Isotopes: protium (1H, 99.98%), deuterium (2H or D, 0.015%), tritium (3H or T, radioactive). D2O = heavy water (moderator in nuclear reactors).",
            "Preparation: Zn + dil. H2SO4, electrolysis of water, reaction of metals with steam. Properties: H2 is colourless, odourless, flammable (explosive with O2/air).",
            "Hydrides: ionic (saline, e.g., NaH), covalent (molecular, e.g., CH4, NH3), metallic (interstitial, e.g., TiH2). Water: universal solvent, H-bonding, density anomaly at 4C.",
            "H2O2: structure H-O-O-H (non-planar, skew). Uses: bleaching, antiseptic, rocket propellant. Decomposes: 2H2O2 -> 2H2O + O2 (catalysed by MnO2, light).",
        ],
        "formulas": [],
        "diagrams": [
            "H2O2 structure: dihedral angle ~111 deg in gas phase, ~90 deg in solid (H-bonding).",
            "Heavy water applications: moderator, tracer in reaction mechanisms.",
        ],
        "pyqTraps": [
            "H2O2 is a BETTER oxidising agent in acidic medium (E° = +1.77 V) than basic; it can also act as reducing agent with strong oxidisers.",
            "Heavy water has HIGHER boiling point (101.4C) and melting point (3.8C) than normal water due to stronger H-bonding.",
        ],
        "revisionRules": [
            "Classify hydrides: ionic (Group 1,2), covalent (p-block), metallic (d-block).",
            "Know H2O2 reactions: with KMnO4 (oxidising), with KI (reducing to I2), with PbS (oxidising to PbSO4).",
        ],
    },
    "chem_ch10": {
        "overview": "s-Block Elements covers Group 1 (alkali metals) and Group 2 (alkaline earth metals) - properties, compounds, and biological importance.",
        "keyFacts": [
            "Group 1: ns1 configuration. Low IE, low density, soft, silvery. Reactivity increases down group. Compounds: oxides (M2O, M2O2, MO2), hydroxides (strong bases), halides, carbonates (stable except Li).",
            "Group 2: ns2. Higher IE, harder, higher melting points. Be shows anomalous behaviour (diagonal relationship with Al). Compounds: oxides MO, hydroxides M(OH)2 (solubility increases down), carbonates (decompose on heating).",
            "Biological importance: Na+/K+ in nerve impulse, fluid balance. Mg2+ in chlorophyll. Ca2+ in bones, muscle contraction, blood clotting.",
            "Diagonal relationship: Li-Mg, Be-Al (similar charge density, electronegativity). Anomalous behaviour of Li and Be due to small size, high charge density.",
        ],
        "formulas": [],
        "diagrams": [
            "Trends in Group 1/2: IE, atomic radius, reactivity, hydration enthalpy.",
            "Diagonal relationship Li-Mg: similar charge density, covalent character, nitrides formation.",
        ],
        "pyqTraps": [
            "Li is the only Group 1 metal forming nitride (Li3N) directly; also forms monoxide (Li2O) not peroxide/superoxide.",
            "Solubility of Group 2 hydroxides INCREASES down group; carbonates/sulphates DECREASE - opposite trends.",
        ],
        "revisionRules": [
            "Memorise diagonal relationship pairs and their shared properties.",
            "Know the trend reversal: thermal stability of carbonates increases down Group 1, decreases down Group 2.",
        ],
    },
    "chem_ch11": {
        "overview": "p-Block Elements (Groups 13-14) covers B, Al, Ga, In, Tl and C, Si, Ge, Sn, Pb - properties, compounds, and anomalous behaviour.",
        "keyFacts": [
            "Group 13: ns2 np1. B is non-metal (electron deficient, forms 3c-2e bonds in B2H6). Al is metal, amphoteric oxide. +3 oxidation state common; +1 stability increases down (Inert pair effect).",
            "Group 14: ns2 np2. C (non-metal, catenation, allotropes: diamond, graphite, fullerenes). Si, Ge (metalloids). Sn, Pb (metals). +4 stability decreases down, +2 increases (Inert pair effect: Pb2+ > Pb4+).",
            "Important compounds: borax (Na2B4O7.10H2O), boric acid (weak Lewis acid), alumina (Al2O3, amphoteric), silica (SiO2, network solid), silicones (R2SiO)n, CO/CO2, SiO2 vs CO2 structure difference.",
            "Allotropes: diamond (sp3, hard), graphite (sp2, layers, lubricant), fullerenes (C60). SiO2: giant covalent network; CO2: molecular gas (p pi-p pi bonding in C=O, not possible for Si=O).",
        ],
        "formulas": [],
        "diagrams": [
            "B2H6 structure: two 3c-2e banana bonds bridging hydrogens.",
            "Diamond vs graphite structure and properties comparison.",
        ],
        "pyqTraps": [
            "B2H6 has 3c-2e bonds (banana bonds) - NOT conventional 2c-2e bonds. Total 12 valence electrons, 8 in terminal B-H, 4 in bridging.",
            "PbO2 is oxidising agent (Pb4+ -> Pb2+); PbO is stable. Inert pair effect: +2 oxidation state becomes more stable than +4 down Group 14.",
        ],
        "revisionRules": [
            "Memorise Inert pair effect: ns2 electrons reluctant to participate in bonding for heavier p-block elements.",
            "Compare SiO2 (network solid, high mp) vs CO2 (molecular gas) - structural difference due to p pi-p pi bonding ability.",
        ],
    },
    "chem_ch12": {
        "overview": "Organic Chemistry - Some Basic Principles and Techniques covers classification, nomenclature, isomerism, purification, and qualitative/quantitative analysis.",
        "keyFacts": [
            "Classification: acyclic/open chain, cyclic/closed chain (alicyclic, aromatic). Functional groups determine properties. Homologous series: CH2 difference, same functional group, graded properties.",
            "IUPAC nomenclature: longest chain, lowest locants, alphabetical substituents, suffix for functional group priority. Isomerism: structural (chain, position, functional, metamerism, tautomerism) and stereoisomerism (geometrical, optical).",
            "Purification: sublimation, crystallisation, distillation (simple, fractional, steam, vacuum), chromatography (TLC, column, GC, HPLC). Qualitative analysis: detection of N, S, halogens (Lassaigne's test).",
            "Quantitative analysis: C, H by combustion; N by Dumas/Kjeldahl; halogens by Carius; S by Carius; P by Carius; O by difference.",
        ],
        "formulas": [],
        "diagrams": [
            "Isomerism classification flowchart: structural vs stereo, and sub-types.",
            "Chromatography principle: stationary vs mobile phase, Rf = distance moved by spot / distance moved by solvent.",
        ],
        "pyqTraps": [
            "Tautomerism involves migration of H with shift of double bond (keto-enol); it is a dynamic equilibrium, not a static isomer.",
            "Lassaigne's test: Na fusion converts N,S,halogens to NaCN, Na2S, NaX which are then detected. Nitrogen detection requires FeSO4 + FeCl3 (Prussian blue).",
        ],
        "revisionRules": [
            "Practise IUPAC naming for complex polyfunctional compounds using priority order: COOH > SO3H > COOR > COCl > CONH2 > CN > CHO > CO > OH > NH2 > alkene > alkyne > halide.",
            "Distinguish constitutional isomers (different connectivity) from stereoisomers (same connectivity, different spatial arrangement).",
        ],
    },
    "chem_ch13": {
        "overview": "Hydrocarbons covers alkanes, alkenes, alkynes, and aromatic hydrocarbons - preparation, properties, and reactions.",
        "keyFacts": [
            "Alkanes: CnH2n+2. Preparation: Wurtz, Kolbe's electrolysis, decarboxylation, reduction. Reactions: free radical halogenation (selectivity 3>2>1), combustion, cracking, isomerisation, aromatisation.",
            "Alkenes: CnH2n. Preparation: dehydration of alcohols, dehydrohalogenation, vicinal dihalides. Reactions: electrophilic addition (Markovnikov), anti-Markovnikov (peroxide effect), ozonolysis, polymerisation.",
            "Alkynes: CnH2n-2. Acidic H (terminal alkynes). Reactions: addition (H2, HX, X2, H2O), ozonolysis, polymerisation. Aromatic: benzene, electrophilic aromatic substitution (nitration, halogenation, Friedel-Crafts).",
            "Directing effects: OH, NH2, NHR, NR2, OR, R (ortho/para directing, activating); NO2, COOH, SO3H, CHO, CN (meta directing, deactivating). Halogens: ortho/para directing but deactivating.",
        ],
        "formulas": [],
        "diagrams": [
            "Electrophilic aromatic substitution mechanism: arenium ion intermediate (sigma complex).",
            "Ozonolysis of alkene: cleavage at double bond giving carbonyl compounds (reductive: Zn/H2O; oxidative: H2O2).",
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
            "Air pollution: CO, SO2, NOx, hydrocarbons, particulates. Effects: smog (classical vs photochemical), acid rain (SO2, NOx -> H2SO4, HNO3), ozone depletion (CFCs -> Cl.), greenhouse effect (CO2, CH4, N2O, CFCs).",
            "Water pollution: BOD, COD, DO. Eutrophication: excess nutrients -> algal bloom -> oxygen depletion. Drinking water standards: pH, hardness, fluoride, arsenic, lead.",
            "Soil pollution: pesticides, industrial waste, heavy metals. Green chemistry: 12 principles (atom economy, less hazardous synthesis, safer solvents, design for degradation, etc.).",
            "Ozone layer: Chapman cycle (O2 + hv -> 2O., O. + O2 -> O3). CFCs release Cl. which catalytically destroys O3. Montreal Protocol phased out CFCs.",
        ],
        "formulas": [],
        "diagrams": [
            "Chapman cycle for ozone formation and destruction.",
            "Photochemical smog mechanism: NO2 + hv -> NO + O., O. + O2 -> O3, O3 + NO -> NO2 + O2.",
        ],
        "pyqTraps": [
            "BOD (Biochemical Oxygen Demand) measures oxygen needed by bacteria to decompose organic matter - HIGHER BOD = MORE polluted.",
            "CO2 is NOT a pollutant in clean air context (it's natural), but IS a greenhouse gas - distinction matters in MCQs.",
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
            "Number of tetrahedral voids = 2 x number of atoms in close packing; octahedral voids = number of atoms.",
        ],
        "revisionRules": [
            "Memorise packing efficiencies: ccp/hcp 74%, bcc 68%, simple cubic 52%.",
            "Know void positions in fcc: octahedral at body centre + edge centres; tetrahedral at 8 tetrahedral sites.",
        ],
    },
    "chem_ch16": {
        "overview": "Solutions covers concentration terms, colligative properties, Raoult's law, and abnormal molar masses.",
        "keyFacts": [
            "Concentration: molarity (mol/L), molality (mol/kg), mole fraction, mass%, ppm. Molality preferred (temp independent).",
            "Raoult's law: PA = PA° xA (volatile solvent). Ideal solutions: Delta H_mix = 0, Delta V_mix = 0, follow Raoult's law over all compositions. Non-ideal: positive/negative deviation.",
            "Colligative properties (depend on number of solute particles): Delta P/P° = xB (relative lowering of vapour pressure), Delta Tb = Kb m (boiling point elevation), Delta Tf = Kf m (freezing point depression), pi = iCRT (osmotic pressure).",
            "Van't Hoff factor i = observed colligative property / theoretical (no dissociation). i > 1 for dissociation, i < 1 for association. Abnormal molar mass: M_obs = M_theoretical / i.",
        ],
        "formulas": [
            "PA = PA° xA",
            "Delta Tb = i Kb m",
            "Delta Tf = i Kf m",
            "pi = i C R T",
            "i = observed / theoretical",
        ],
        "diagrams": [
            "Vapour pressure vs composition for ideal, positive deviation (acetone+CS2), negative deviation (chloroform+acetone).",
            "Osmotic pressure setup: semipermeable membrane, solvent flow, equilibrium height.",
        ],
        "pyqTraps": [
            "Molality (mol/kg solvent) is temperature independent; molarity (mol/L solution) changes with temperature.",
            "For electrolytes, i = 1 + alpha(nu - 1) where nu = total ions per formula unit. e.g., NaCl nu=2, CaCl2 nu=3.",
        ],
        "revisionRules": [
            "Memorise four colligative properties and their formulas with van't Hoff factor i.",
            "Positive deviation: A-B interactions weaker than A-A/B-B (e.g., ethanol+cyclohexane). Negative deviation: A-B stronger (e.g., chloroform+acetone H-bonding).",
        ],
    },
    "chem_ch17": {
        "overview": "Electrochemistry covers electrochemical cells, Nernst equation, conductance, batteries, fuel cells, and corrosion.",
        "keyFacts": [
            "Galvanic cell: spontaneous, chemical to electrical. Electrolytic: non-spontaneous, electrical to chemical. Cell notation: anode | anode electrolyte || cathode electrolyte | cathode.",
            "Nernst equation: E = E° - (RT/nF) ln Q = E° - (0.0591/n) log Q (298 K). E_cell = E_cathode - E_anode (both reduction potentials).",
            "Conductance: kappa = 1/rho (S/m). Molar conductivity: Lambda_m = kappa/c (S cm^2/mol). Kohlrausch's law: Lambda_m° = lambda°_+ + lambda°_-. Strong electrolytes: Lambda_m = Lambda_m° - A sqrt(c). Weak: Ostwald's dilution law.",
            "Batteries: primary (Leclanche, alkaline, Hg, Ag2O, Li). Secondary (lead-acid, Ni-Cd, Ni-MH, Li-ion). Fuel cells: H2-O2 (2H2 + O2 -> 2H2O). Corrosion: electrochemical, prevention (cathodic protection, galvanising, sacrificial anode).",
        ],
        "formulas": [
            "E = E° - (0.0591/n) log Q",
            "Lambda_m = kappa/c",
            "Lambda_m° = lambda°_+ + lambda°_-",
            "Delta G° = -nFE°_cell",
        ],
        "diagrams": [
            "Daniel cell and its Nernst equation application.",
            "Lead-acid battery: charging (PbSO4 -> Pb/PbO2) and discharging (Pb/PbO2 -> PbSO4) reactions.",
        ],
        "pyqTraps": [
            "In Nernst equation, Q = [products]/[reactants] with ACTIVITIES (approx concentrations for dilute). Pure solids/liquids have activity = 1.",
            "Conductivity kappa decreases with dilution; molar conductivity Lambda_m INCREASES with dilution (more volume per mole).",
        ],
        "revisionRules": [
            "Apply Nernst equation for concentration cells and non-standard conditions.",
            "Memorise Kohlrausch's law: Lambda_m° of strong electrolyte = sum of limiting ionic conductivities.",
        ],
    },
    "chem_ch18": {
        "overview": "Chemical Kinetics covers rate laws, order, molecularity, integrated rate equations, Arrhenius equation, and catalysis.",
        "keyFacts": [
            "Rate law: rate = k[A]^x[B]^y. Order = x+y (experimental, can be fractional/zero/negative). Molecularity = molecules in elementary step (integer, <=3).",
            "Integrated rate equations: Zero order: [A] = [A]0 - kt. First order: ln[A]0/[A] = kt, t1/2 = ln2/k. Second order: 1/[A] = 1/[A]0 + kt, t1/2 = 1/k[A]0. Pseudo-first order: one reactant in large excess.",
            "Arrhenius: k = A e^(-Ea/RT). log k = log A - Ea/2.303RT. Temperature coefficient: k_T+10/k_T approx 2-3. Ea from slope of ln k vs 1/T.",
            "Catalysis: homogeneous (same phase), heterogeneous (different phase). Enzyme catalysis: Michaelis-Menten. Adsorption: physisorption (weak, multi-layer) vs chemisorption (strong, mono-layer).",
        ],
        "formulas": [
            "ln[A]0/[A] = kt (first order)",
            "t1/2 = ln2/k (first order)",
            "k = A e^(-Ea/RT)",
            "log k = log A - Ea/2.303RT",
        ],
        "diagrams": [
            "Concentration vs time for zero, first, second order reactions.",
            "Arrhenius plot: ln k vs 1/T (straight line, slope = -Ea/R).",
        ],
        "pyqTraps": [
            "Order is EXPERIMENTAL (from rate law); molecularity is THEORETICAL (from mechanism). Order can be fractional/zero; molecularity is integer 1,2,3.",
            "For first order, t1/2 is INDEPENDENT of initial concentration. For zero/second order, t1/2 depends on [A]0.",
        ],
        "revisionRules": [
            "Memorise integrated rate equations and half-life formulas for orders 0, 1, 2.",
            "Distinguish between Arrhenius pre-exponential factor A (frequency factor) and Ea (activation energy).",
        ],
    },
    "chem_ch19": {
        "overview": "Surface Chemistry covers adsorption, catalysis, colloids, emulsions, and applications.",
        "keyFacts": [
            "Adsorption: physisorption (van der Waals, reversible, low enthalpy ~20-40 kJ/mol, multi-layer, decreases with T) vs chemisorption (chemical bond, irreversible, high enthalpy ~80-240 kJ/mol, mono-layer, increases then decreases with T).",
            "Adsorption isotherms: Freundlich (x/m = kP^(1/n)), Langmuir (monolayer, x/m = k'P/(1+bP)). BET equation for multi-layer (surface area measurement).",
            "Colloids: 1 nm - 1000 nm. Classification: lyophilic (stable, reversible) vs lyophobic (unstable, irreversible). Types: sol, gel, aerosol, foam, emulsion. Tyndall effect, Brownian motion, electrophoresis.",
            "Emulsions: O/W (milk) and W/O (cold cream). Emulsifiers: soaps, detergents, proteins. Demulsification: heating, freezing, centrifugation. Applications: soaps (micelles, CMC), catalysis (heterogeneous), medicine (drug delivery).",
        ],
        "formulas": [
            "x/m = kP^(1/n) (Freundlich)",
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
            "Know the mechanism of coagulation: Hardy-Schulze rule (coagulating power proportional to charge^6).",
        ],
    },
    "chem_ch20": {
        "overview": "General Principles and Processes of Isolation of Elements covers occurrence, concentration, extraction, and refining of metals.",
        "keyFacts": [
            "Occurrence: native (Au, Pt), oxide ores (haematite Fe2O3, bauxite Al2O3), sulphide ores (galena PbS, zinc blende ZnS), carbonate ores (limestone CaCO3).",
            "Concentration: hydraulic washing (gravity), magnetic separation, froth flotation (sulphide ores), leaching (Au/Ag with CN-, Al with NaOH).",
            "Extraction: roasting (sulphide -> oxide), calcination (carbonate -> oxide), smelting (reduction with C/CO), electrolytic reduction (Al, Mg), thermal reduction (Fe, Zn). Ellingham diagram: Delta G° vs T for oxides.",
            "Refining: distillation (low bp: Zn, Hg), liquation (low mp: Sn), electrolytic (Cu, Ag, Au), zone refining (ultra-pure Si, Ge), vapour phase (Ni(CO)4, TiI4), chromatographic.",
        ],
        "formulas": [],
        "diagrams": [
            "Ellingham diagram: Delta G° vs T lines for metal oxides - lower line = more stable oxide, better reducing agent.",
            "Blast furnace for Fe extraction: zones (combustion, reduction, slag formation) with reactions.",
        ],
        "pyqTraps": [
            "Ellingham diagram: ANY metal can reduce the oxide of a metal HIGHER on the diagram (more negative Delta G°). Carbon line slopes downward (C + O2 -> CO2, entropy increases).",
            "Zone refining works for HIGH purity (semiconductors) because impurities concentrate at one end (segregation coefficient < 1).",
        ],
        "revisionRules": [
            "Memorise the sequence: concentration -> calcination/roasting -> reduction -> refining.",
            "Know the extraction method for key metals: Al (Hall-Heroult electrolysis), Fe (blast furnace), Cu (smelting + electrolytic refining), Zn (roasting + electrolysis/distillation).",
        ],
    },
    "chem_ch21": {
        "overview": "p-Block Elements (Groups 15-18) covers N, P, As, Sb, Bi; O, S, Se, Te, Po; halogens; noble gases - properties, compounds, and trends.",
        "keyFacts": [
            "Group 15: ns2 np3. N: diatomic N2 (triple bond, inert), NH3 (Haber process), HNO3 (Ostwald process), oxides (N2O, NO, N2O3, NO2, N2O5). P: allotropes (white, red, black), PH3, PCl3/PCl5, oxoacids (H3PO4, H3PO3).",
            "Group 16: ns2 np4. O: O2, O3 (ozone). S: allotropes (rhombic, monoclinic), H2S, SO2, SO3, H2SO4 (Contact process). Oxoacids of S: H2SO3, H2S2O3, H2S2O7, H2SO4.",
            "Group 17: ns2 np5. Halogens: F2 (most reactive), Cl2, Br2, I2. Oxidising power: F2 > Cl2 > Br2 > I2. Interhalogen compounds (XY, XY3, XY5, XY7). Oxoacids: HOCl, HClO2, HClO3, HClO4 (acid strength increases with O).",
            "Group 18: ns2 np6. Noble gases: He, Ne, Ar, Kr, Xe, Rn. Inert but Xe forms compounds (XeF2, XeF4, XeF6, XeO3, XeOF4). Uses: He (cryogenics), Ar (welding), Ne (lights).",
        ],
        "formulas": [],
        "diagrams": [
            "Oxoacids of N, P, S, Cl structures showing oxidation states.",
            "Trends in Group 15-18: atomic size, IE, electronegativity, oxidising power.",
        ],
        "pyqTraps": [
            "NH3 is a Lewis BASE (lone pair on N); H3PO4 is tribasic, H3PO3 is dibasic (one H attached to P), H3PO2 is monobasic - basicity not = number of H atoms.",
            "Interhalogen XY7 exists only for IF7 (largest central atom I, smallest F). ClF7 does not exist.",
        ],
        "revisionRules": [
            "Memorise oxoacid names and oxidation states: HNO3 (+5), H3PO4 (+5), H2SO4 (+6), HClO4 (+7).",
            "Know the trend: oxidising power of halogens decreases down group; reducing power of hydrogen halides increases.",
        ],
    },
    "chem_ch22": {
        "overview": "d- and f-Block Elements covers transition metals (3d, 4d, 5d) and inner transition elements (lanthanoids, actinoids).",
        "keyFacts": [
            "Transition metals: (n-1)d1-10 ns0-2. Variable oxidation states (Sc +3 to Mn +7). Complex formation (crystal field theory). Magnetic properties (unpaired electrons). Catalytic activity. Interstitial compounds. Alloys.",
            "Lanthanoids: 4f1-14 5d0-1 6s2. Lanthanoid contraction: gradual decrease in size (poor shielding of 4f). Consequences: Zr/Hf, Nb/Ta, Mo/W similar sizes. Eu2+, Yb2+ stable (f7, f14). Uses: misch metal, phosphors.",
            "Actinoids: 5f1-14 6d0-1 7s2. Radioactive. Wider range of oxidation states (Th +4, U +3 to +6). Actinoid contraction. Comparison: 5f orbitals more extended than 4f -> more covalent bonding.",
            "Coordination compounds: Werner's theory. Ligands: monodentate, bidentate (en, ox), polydentate (EDTA). Chelate effect: chelating ligands form more stable complexes. Isomerism: ionisation, hydrate, linkage, coordination, geometrical, optical.",
        ],
        "formulas": [],
        "diagrams": [
            "d-orbital splitting in octahedral (t2g, eg), tetrahedral, square planar fields.",
            "Lanthanoid contraction graph: ionic radius vs atomic number.",
        ],
        "pyqTraps": [
            "Lanthanoid contraction makes 4d and 5d elements (Zr/Hf, Nb/Ta) nearly identical in size - chemical separation difficult.",
            "Actinoids show WIDER range of oxidation states than lanthanoids due to 5f orbitals being less core-like (more extended).",
        ],
        "revisionRules": [
            "Memorise lanthanoid contraction and its consequences on 4d/5d element similarity.",
            "Know the CFSE for d1 to d10 in octahedral field: t2g^n eg^m, CFSE = (-0.4n + 0.6m)Delta0.",
        ],
    },
    "chem_ch23": {
        "overview": "Coordination Compounds covers Werner's theory, nomenclature, isomerism, bonding theories (VBT, CFT), and applications.",
        "keyFacts": [
            "Werner: primary valence (oxidation state), secondary valence (coordination number). Coordination sphere [MLn] and ionisation sphere.",
            "Nomenclature: ligands first (alphabetical, prefixes di/tri/tetra, bis/tris/tetrakis for complex ligands), then metal with oxidation state in Roman numerals. Anionic complex ends in -ate.",
            "Isomerism: ionisation (different counter ions), hydrate (water inside/outside sphere), linkage (ambidentate ligands: NO2-/ONO-, SCN-/NCS-), coordination, geometrical (cis/trans, fac/mer), optical (enantiomers, chiral).",
            "Theories: VBT (hybridisation, inner/outer orbital complexes). CFT (d-orbital splitting: octahedral t2g < eg, Delta0; tetrahedral e < t2, Delta_t = 4/9 Delta0). Spectrochemical series: I- < Br- < SCN- < Cl- < F- < OH- < H2O < NH3 < en < NO2- < CN- < CO (weak to strong field).",
            "Applications: haemoglobin (Fe2+-porphyrin), chlorophyll (Mg-porphyrin), vitamin B12 (Co-corrin), cisplatin (Pt(NH3)2Cl2, anticancer), EDTA (chelation therapy).",
        ],
        "formulas": [
            "CFSE = (-0.4 n_t2g + 0.6 n_eg) Delta0",
            "CFSE (tetrahedral) = (-0.6 n_e + 0.4 n_t2) Delta_t",
        ],
        "diagrams": [
            "d-orbital splitting in octahedral and tetrahedral fields with electron filling for d1-d10.",
            "Geometrical isomerism in [Ma2b2], [Ma3b3] (fac/mer), and optical isomerism in [M(AA)3], [M(AA)2b2].",
        ],
        "pyqTraps": [
            "Strong field ligands (CN-, CO) cause LARGE Delta0 -> low spin complexes for d4-d7. Weak field (H2O, F-) cause SMALL Delta0 -> high spin.",
            "Chelate effect: chelating ligands form MORE stable complexes due to ENTROPY increase (more free particles released).",
        ],
        "revisionRules": [
            "Memorise spectrochemical series and resulting high/low spin configurations for d4-d7.",
            "Practise identifying all types of isomerism with examples.",
        ],
    },
    "chem_ch24": {
        "overview": "Haloalkanes and Haloarenes covers preparation, properties, reactions (SN1, SN2), and elimination vs substitution.",
        "keyFacts": [
            "Preparation: from alcohols (HX, PX3, SOCl2), hydrocarbons (free radical halogenation, addition to alkenes/alkynes). Haloarenes: electrophilic aromatic substitution (Sandmeyer, Gattermann).",
            "SN1: unimolecular, carbocation intermediate, rate = k[RX], 1st order, racemisation (with inversion/retention), 3 > 2 > 1. SN2: bimolecular, backside attack, rate = k[RX][Nu-], 2nd order, inversion (Walden), 1 > 2 > 3.",
            "Elimination: E1 (carbocation, Zaitsev product) vs E2 (concerted, anti-periplanar, strong base). Competition: SN1/E1 (weak base/nucleophile, polar protic); SN2/E2 (strong base/nucleophile, polar aprotic).",
            "Haloarenes: less reactive (C-X partial double bond character, resonance). Nucleophilic substitution only under forcing conditions (high T/P, Cu catalyst - Ullmann, or benzyne mechanism with NaNH2).",
        ],
        "formulas": [],
        "diagrams": [
            "SN1 vs SN2 mechanism comparison: energy profile, stereochemistry, rate law.",
            "Benzyne mechanism for chlorobenzene + NaNH2: elimination of HX, nucleophilic attack on benzyne.",
        ],
        "pyqTraps": [
            "SN1: racemisation (not complete inversion). SN2: complete INVERSION (Walden inversion). Tertiary halides undergo SN1, NOT SN2 (steric hindrance).",
            "In haloarenes, -I effect of halogen withdraws electrons from ring (deactivating), but +R donates (ortho/para directing). Net: deactivating, ortho/para directing.",
        ],
        "revisionRules": [
            "Memorise SN1/SN2/E1/E2 conditions: substrate, nucleophile/base, solvent, stereochemistry, rate law.",
            "Know the reactivity order: allyl approx benzyl > 3 > 2 > 1 > methyl (for SN1, carbocation stability); reverse for SN2.",
        ],
    },
    "chem_ch25": {
        "overview": "Alcohols, Phenols and Ethers covers preparation, properties, acidic nature, and reactions (substitution, elimination, oxidation).",
        "keyFacts": [
            "Alcohols: 1, 2, 3. Preparation: hydration of alkenes, Grignard + carbonyl, reduction of carbonyls. Reactions: dehydration (E1, Zaitsev), oxidation (1 -> aldehyde -> acid, 2 -> ketone, 3 resistant), esterification, Lucas test (ZnCl2/HCl: 3 immediate, 2 5-10 min, 1 no reaction).",
            "Phenols: acidic (pKa ~10, more acidic than alcohols due to resonance stabilised phenoxide). Reactions: electrophilic substitution (ortho/para), Kolbe's reaction (salicylic acid), Reimer-Tiemann (salicylaldehyde), Fries rearrangement.",
            "Ethers: R-O-R'. Preparation: Williamson (alkoxide + alkyl halide), dehydration of alcohols. Cleavage: HI/HBr (SN2 for 1, SN1 for 3). Anisole undergoes electrophilic substitution.",
            "Distinction: Lucas test (alcohols), ferric chloride (phenols), iodoform test (CH3CH(OH)R and CH3COR).",
        ],
        "formulas": [],
        "diagrams": [
            "Lucas test mechanism and time for 1/2/3 alcohols.",
            "Phenol resonance structures showing delocalisation of negative charge in phenoxide.",
        ],
        "pyqTraps": [
            "Lucas test: 3 alcohol reacts IMMEDIATELY (turbidity); 2 in 5-10 min; 1 does not react at room temperature.",
            "Phenol is MORE acidic than alcohols (pKa ~10 vs ~16-18) due to resonance stabilisation of phenoxide ion. Electron-withdrawing groups increase acidity; electron-donating decrease.",
        ],
        "revisionRules": [
            "Memorise oxidation products: 1 alcohol -> aldehyde (PCC) -> acid (KMnO4/K2Cr2O7); 2 -> ketone; 3 resistant.",
            "Phenol ortho/para directing: OH group activates ring via +R effect. Kolbe's reaction: phenoxide + CO2 -> salicylate (ortho).",
        ],
    },
    "chem_ch26": {
        "overview": "Aldehydes, Ketones and Carboxylic Acids covers nucleophilic addition, oxidation-reduction, acidity, and derivatives.",
        "keyFacts": [
            "Nucleophilic addition: >C=O polar, carbon electrophilic. HCN (cyanohydrin), NaHSO3 (bisulphite), Grignard (alcohols), alcohols (acetals/ketals), NH2OH (oximes), NH2NH2 (hydrazones), semicarbazide. 2,4-DNP test for carbonyls.",
            "Reduction: LiAlH4 (strong, to alcohols), NaBH4 (mild, aldehydes/ketones only), Clemmensen (Zn-Hg/HCl, to hydrocarbon), Wolff-Kishner (NH2NH2/KOH, to hydrocarbon).",
            "Oxidation: aldehydes easily oxidised (Tollens', Fehling's, Benedict's); ketones resist mild oxidation. Carboxylic acids: pKa ~4-5, stronger than phenols/alcohols. Decarboxylation (Kolbe's electrolysis, Hunsdiecker).",
            "Derivatives: acyl chloride (SOCl2), anhydride, ester (Fischer), amide. Reactivity: acyl chloride > anhydride > ester > amide. Hydrolysis: acid/base catalysed.",
        ],
        "formulas": [],
        "diagrams": [
            "Nucleophilic addition mechanism: tetrahedral intermediate, protonation.",
            "Aldehyde vs ketone distinction: Tollens' (Ag mirror), Fehling's (red ppt), Benedict's (red ppt).",
        ],
        "pyqTraps": [
            "Fehling's/Benedict's test: aldehydes give RED ppt (Cu2O); ketones do NOT react (except alpha-hydroxy ketones).",
            "LiAlH4 reduces EVERYTHING (acids, esters, amides, nitriles); NaBH4 reduces ONLY aldehydes and ketones (not acids, esters, amides).",
        ],
        "revisionRules": [
            "Memorise nucleophilic addition reagents and their products: HCN (cyanohydrin), RMgX (alcohol after hydrolysis), NH2OH (oxime).",
            "Know the distinction tests: Tollens', Fehling's, Benedict's, 2,4-DNP, iodoform (CH3CO- and CH3CH(OH)-).",
        ],
    },
    "chem_ch27": {
        "overview": "Amines covers classification, preparation, basicity, reactions (Hofmann degradation, diazotisation), and distinction tests.",
        "keyFacts": [
            "Classification: 1 (RNH2), 2 (R2NH), 3 (R3N), quaternary (R4N+). Basicity: aliphatic amines > NH3 (electron donation), aromatic amines < NH3 (resonance delocalisation). Order: 2 > 1 > 3 > NH3 (in water, due to solvation/steric/hydrogen bonding).",
            "Preparation: reduction of nitro compounds (Sn/HCl, H2/Pd), ammonolysis of alkyl halides, Gabriel phthalimide (1 only), Hofmann rearrangement (amide -> amine with Br2/NaOH), reduction of nitriles/amides.",
            "Reactions: alkylation (exhaustive methylation -> quaternary salt), acylation, carbylamine test (1 amine + CHCl3/KOH -> isocyanide), Hinsberg test (benzenesulphonyl chloride: 1 soluble, 2 insoluble, 3 no reaction).",
            "Diazotisation: ArNH2 + NaNO2/HCl (0-5C) -> ArN2+Cl- (diazonium salt). Coupling with phenol/amine -> azo dyes. Replacement reactions: Sandmeyer (Cu+), Gattermann (Cu/HCl), reduction (H3PO2).",
        ],
        "formulas": [],
        "diagrams": [
            "Hinsberg test mechanism: 1 forms soluble sulphonamide, 2 insoluble, 3 no reaction.",
            "Diazotisation and coupling mechanism for azo dye formation.",
        ],
        "pyqTraps": [
            "Basicity order in WATER: 2 > 1 > 3 > NH3 (not gas phase order 3 > 2 > 1 > NH3). Reason: solvation of ammonium ions decreases with substitution.",
            "Hinsberg test: 1 amine -> soluble sulphonamide (NaOH); 2 -> insoluble; 3 -> no reaction. Do NOT confuse with carbylamine (isocyanide test for 1 only).",
        ],
        "revisionRules": [
            "Memorise basicity order in aqueous vs gas phase and the reason (solvation vs electron donation).",
            "Practise diazonium salt reactions: Sandmeyer, Gattermann, replacement with H/OH/CN, coupling for azo dyes.",
        ],
    },
    "chem_ch28": {
        "overview": "Biomolecules covers carbohydrates, proteins, enzymes, vitamins, nucleic acids, and hormones.",
        "keyFacts": [
            "Carbohydrates: monosaccharides (glucose, fructose), disaccharides (sucrose, maltose, lactose), polysaccharides (starch, cellulose, glycogen). Glucose: cyclic (alpha/beta pyranose), mutarotation, anomers. Glycosidic linkage.",
            "Proteins: amino acids (alpha-amino, zwitterion, isoelectric point). Peptide bond (amide linkage). Structure: primary (sequence), secondary (alpha-helix H-bonds, beta-sheet), tertiary (3D folding), quaternary (subunits). Denaturation: loss of 2/3/4 structure.",
            "Enzymes: biological catalysts (protein mostly). Specificity (lock-key, induced fit). Factors: pH, T, substrate concentration. Inhibition: competitive (active site), non-competitive (allosteric), uncompetitive. Coenzymes (vitamins).",
            "Nucleic acids: DNA (deoxyribose, A-T, G-C, double helix, anti-parallel), RNA (ribose, A-U, G-C, single-stranded). Replication, transcription, translation. Genetic code (triplet, degenerate, universal). Vitamins: fat-soluble (A,D,E,K) vs water-soluble (B complex, C). Hormones: steroid (lipid-soluble), peptide (water-soluble).",
        ],
        "formulas": [],
        "diagrams": [
            "Glucose cyclic forms (alpha/beta-D-glucopyranose) and mutarotation.",
            "DNA double helix: base pairing (A=T, G≡C), anti-parallel strands, major/minor grooves.",
        ],
        "pyqTraps": [
            "Glycosidic linkage: alpha-1,4 in maltose/starch, beta-1,4 in cellobiose/cellulose - beta-linkage cannot be digested by humans (no beta-glucosidase).",
            "Denaturation affects 2/3/4 structure ONLY; primary structure (peptide bonds) remains intact.",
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
            "Molecular mass: number average (Mn), weight average (Mw), polydispersity index (PDI = Mw/Mn >= 1). Rubber: natural (cis-polyisoprene), vulcanisation (S cross-links). Synthetic rubbers: neoprene, Buna-N, Buna-S.",
            "Biodegradable: PHBV (poly-beta-hydroxybutyrate-co-beta-hydroxyvalerate), PLA, PGA. Commercial: LDPE, HDPE, PP, PS, PVC, PET, PMMA, PTFE (Teflon).",
        ],
        "formulas": [],
        "diagrams": [
            "Addition vs condensation polymerisation comparison.",
            "Vulcanisation: sulphur cross-links between polyisoprene chains.",
        ],
        "pyqTraps": [
            "Addition polymers retain all atoms of monomer; condensation polymers lose small molecules (H2O, NH3, HCl).",
            "Nylon-6,6 (hexamethylenediamine + adipic acid) vs Nylon-6 (caprolactam ring-opening) - both polyamides, different monomers.",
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
            "Antibiotics: bactericidal (kill) vs bacteriostatic (inhibit). Broad spectrum vs narrow. Resistance: mutation, plasmid transfer. Sulpha drugs (p-aminobenzenesulphonamide) - structural analogues of PABA.",
            "Food additives: preservatives (benzoates, sorbates, nitrites), antioxidants (BHT, BHA), artificial sweeteners (saccharin, aspartame, sucralose), flavours, colours. Cleansing agents: soaps (fatty acid salts, micelle), synthetic detergents (anionic SDS, cationic, non-ionic, zwitterionic).",
            "Soaps don't work in hard water (Ca2+/Mg2+ form scum). Detergents work in hard water. Builders (phosphates, zeolites) soften water. Biodegradable detergents: straight chain alkylbenzene sulphonates.",
        ],
        "formulas": [],
        "diagrams": [
            "Soap micelle: hydrophobic tails inward, hydrophilic heads outward.",
            "Drug classification flowchart by pharmacological action.",
        ],
        "pyqTraps": [
            "Antiseptics applied to LIVING tissue (skin, wounds); disinfectants applied to NON-LIVING surfaces (floors, instruments).",
            "Soaps fail in hard water due to Ca2+/Mg2+ precipitation; detergents with sulphonate groups do not precipitate.",
        ],
        "revisionRules": [
            "Memorise drug classes with one example each: analgesic (paracetamol), antibiotic (penicillin), antacid (Mg(OH)2), antihistamine (cetirizine), tranquiliser (diazepam).",
            "Distinguish narrow spectrum (penicillin G) vs broad spectrum (tetracycline, chloramphenicol) antibiotics.",
        ],
    },
}

def escape_dart_string(s):
    """Escape single quotes and backslashes for Dart string literals."""
    return s.replace("\\", "\\\\").replace("'", "\\'")

def generate_dart_entry(chapter_id, content):
    """Generate a single StudyResourceContent entry in Dart format."""
    lines = []
    lines.append(f"  '{chapter_id}': StudyResourceContent(")
    lines.append(f"    chapterId: '{chapter_id}',")
    lines.append(f"    overview:")
    lines.append(f"        '{escape_dart_string(content['overview'])}',")
    lines.append(f"    keyFacts: [")
    for kf in content['keyFacts']:
        lines.append(f"      '{escape_dart_string(kf)}',")
    lines.append(f"    ],")
    if content['formulas']:
        lines.append(f"    formulas: [")
        for f in content['formulas']:
            lines.append(f"      '{escape_dart_string(f)}',")
        lines.append(f"    ],")
    else:
        lines.append(f"    formulas: [],")
    lines.append(f"    diagrams: [")
    for dg in content['diagrams']:
        lines.append(f"      '{escape_dart_string(dg)}',")
    lines.append(f"    ],")
    lines.append(f"    pyqTraps: [")
    for pt in content['pyqTraps']:
        lines.append(f"      '{escape_dart_string(pt)}',")
    lines.append(f"    ],")
    lines.append(f"    revisionRules: [")
    for rr in content['revisionRules']:
        lines.append(f"      '{escape_dart_string(rr)}',")
    lines.append(f"    ],")
    lines.append(f"  ),")
    return "\n".join(lines)

def main():
    # Read the current file
    with open(r"C:\Codes\Mitosis\lib\core\models\study_resource_content.dart", "r", encoding="utf-8") as f:
        content = f.read()

    # Find the closing }; and insert before it
    insert_pos = content.rfind("};")
    if insert_pos == -1:
        print("ERROR: Could not find closing };")
        return

    # Generate all new entries
    new_entries = []
    
    # Physics entries (sorted)
    for cid in sorted(PHYSICS_CONTENT.keys()):
        new_entries.append(generate_dart_entry(cid, PHYSICS_CONTENT[cid]))
    
    # Chemistry entries (sorted)
    for cid in sorted(CHEMISTRY_CONTENT.keys()):
        new_entries.append(generate_dart_entry(cid, CHEMISTRY_CONTENT[cid]))

    new_content = "\n".join(new_entries) + "\n"

    # Insert before the closing };
    final_content = content[:insert_pos] + new_content + content[insert_pos:]

    # Write back
    with open(r"C:\Codes\Mitosis\lib\core\models\study_resource_content.dart", "w", encoding="utf-8") as f:
        f.write(final_content)

    print(f"Added {len(PHYSICS_CONTENT)} Physics + {len(CHEMISTRY_CONTENT)} Chemistry entries")

if __name__ == "__main__":
    main()