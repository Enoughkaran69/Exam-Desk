import Foundation

struct StudyUnit: Codable {
    let title: String
    let topics: [String]
    init(_ title: String, _ topics: [String]) { self.title = title; self.topics = topics }
}

// Theory units from the supplied Sharda University 2026–30 syllabus.
var studyUnits: [[StudyUnit]] = [
    [
        StudyUnit("Calculus", [
            "Differentiation, successive differentiation, Taylor and Maclaurin theorems, indeterminate forms and L’Hôpital’s rule",
            "Partial and total derivatives, Euler’s theorem for homogeneous functions, maxima and minima of two variables",
            "Double integration and its applications"
        ]),
        StudyUnit("Basic Algebra", [
            "Sets, relations and functions", "Groups and subgroups", "Cyclic groups, rings and fields"
        ]),
        StudyUnit("Matrices", [
            "Matrix operations, multiplication, symmetric, skew-symmetric and orthogonal matrices",
            "Determinants, rank, systems of linear equations, dependence and independence, Cramer’s rule",
            "Inverse by elementary transformations, Gauss and Gauss–Jordan elimination, eigenvalues, eigenvectors and diagonalization"
        ]),
        StudyUnit("Vector Space and Linear Transformation", [
            "Vector spaces, linear dependence and independence, basis and dimension",
            "Linear transformations and maps", "Range, kernel, rank and nullity"
        ]),
        StudyUnit("Inverse and Gram–Schmidt", [
            "Inverse of a linear transformation and its associated matrix",
            "Inner product spaces", "Gram–Schmidt orthogonalization"
        ])
    ],
    [
        StudyUnit("Visual Thinking and Problem Understanding", [
            "Mental models, external representations and computational thinking",
            "Sketches, mind maps, lists, tables, timelines and storyboards",
            "Decomposition, pattern recognition, abstraction and algorithmic thinking"
        ]),
        StudyUnit("Visualizing Processes and Logic", [
            "Flowchart symbols, control structures, branching, loops and input/output",
            "Decision tables and truth tables", "Dry runs, state tables and variable tracking"
        ]),
        StudyUnit("Decomposition, Patterns and Reuse", [
            "Break problems into subtasks", "Recognize repeated structures and subproblems",
            "Abstract essential details"
        ]),
        StudyUnit("Visualizing Simple Systems and Data", [
            "Identify entities and relationships", "Draw simple UML-style diagrams",
            "Represent data with tables, rows, columns and keys; check consistency"
        ]),
        StudyUnit("Visual Solution Blueprinting", [
            "Integrate requirements sketches, flowcharts, UML and algorithm visualizations",
            "Create a complete visual solution pack", "Apply clear and ethical visual communication"
        ])
    ],
    [
        StudyUnit("Introduction to C Programming", [
            "C variables, constants, identifiers and keywords",
            "Data types, format specifiers, modifiers and type casting",
            "Operators, expressions, associativity and precedence"
        ]),
        StudyUnit("Control Statements", [
            "If, if–else, nested conditions, else–if and switch",
            "While, do–while, for, nested loops and pattern printing",
            "Goto, break and continue"
        ]),
        StudyUnit("Functions and Arrays", [
            "Function declarations, definitions, calls, recursion and storage classes",
            "Preprocessor directives, operators and macros",
            "One- and two-dimensional arrays, traversal and manipulation"
        ]),
        StudyUnit("Pointers and Strings", [
            "Pointer declarations, arithmetic, arrays of pointers and pointer to pointer",
            "Dynamic memory allocation, call by reference and passing arrays",
            "String functions, manipulation and command-line arguments"
        ]),
        StudyUnit("User-Defined Types and File Handling", [
            "Structures, unions, typedef and enumerations",
            "Nested and self-referential structures, arrays of structures, passing to functions",
            "File handling and file operations"
        ])
    ],
    [
        StudyUnit("Semiconductor Physics", [
            "Energy bands, intrinsic semiconductors, Fermi levels, mobility and conductivity",
            "n-type and p-type doping, drift, diffusion and Hall effect",
            "p–n junction, depletion region, barrier potential, avalanche and Zener breakdown"
        ]),
        StudyUnit("Laser Physics and Optoelectronic Sources", [
            "Coherent sources, spontaneous and stimulated radiation",
            "Population inversion, pumping, active components and optical gain",
            "LED and semiconductor laser construction and working"
        ]),
        StudyUnit("Fiber Optics", [
            "Fiber structure and light guidance", "Acceptance angle, cone, numerical aperture and fiber types",
            "Attenuation, dispersion and applications"
        ]),
        StudyUnit("Electromagnetism", [
            "Gauss’s theorem and Biot–Savart law for a circular loop",
            "Ampère’s law, electromagnetic induction and Faraday’s law",
            "Maxwell’s equations and speed of electromagnetic waves"
        ]),
        StudyUnit("Quantum Mechanics", [
            "Limits of classical physics, wave–particle duality and de Broglie wavelength",
            "Davisson–Germer experiment and Schrödinger wave equation",
            "Particle in a one-dimensional box"
        ])
    ],
    [
        StudyUnit("The Art of Presentation Skills", [
            "Content, cosmetics and presenter; structure openings and conclusions",
            "Voice modulation, body language, eye contact and pacing", "Practice group presentations"
        ]),
        StudyUnit("Communication Readiness", [
            "Toastmasters-style icebreaker speeches and vocal variety",
            "Body language and stage presence", "Impromptu speaking and speech delivery"
        ]),
        StudyUnit("Debates and Group Discussion", [
            "Structure and present arguments", "Active listening and turn-taking",
            "Critical thinking, rebuttals and counterarguments"
        ]),
        StudyUnit("LSRW", [
            "Listening, introductions, self-branding, extempore and JAM speaking",
            "Reading, skimming, scanning, inference and vocabulary",
            "Clear writing, grammar, organization, editing and tone"
        ]),
        StudyUnit("Voice and Accent Essentials", [
            "Reduce mother tongue interference", "Practice neutral English pronunciation",
            "Develop clear professional-sounding speech"
        ]),
        StudyUnit("Verbal Ability", [
            "Cloze tests and sentence completion", "Vocabulary and reading comprehension",
            "Error spotting and correction"
        ])
    ],
    [
        StudyUnit("Introduction to Indian Knowledge System", [
            "Historical geography and natural endowments of Bharat",
            "Nature, philosophy and character of Indian knowledge systems",
            "Vedas, their components and Vedangas"
        ]),
        StudyUnit("Indian Mathematics", [
            "Vedic numbers, fractions, geometry and decimal nomenclature",
            "Zero, infinity, Sulba Sutras and decimal place value",
            "Baudhayana, Pingala, Aryabhatta, Varahmihira and Bhaskara I and II"
        ]),
        StudyUnit("Indian Astronomy", [
            "Vedic observations of Surya, Candra, Naksatra and Graha",
            "Major texts including Vedanga Jyotisa and Surya Siddhanta",
            "Eclipse inscriptions and astronomical instruments"
        ]),
        StudyUnit("Rasashastra", [
            "Objectives, metals and minerals", "Shodhana, Bhavana, Marana and Bhasma",
            "Major Rasashastra texts"
        ]),
        StudyUnit("Health Sciences of Ancient India", [
            "Ayurveda, Triguna, Panchamahabhuta and Saptadhatu",
            "Dosas, Dinacarya, Ritucarya and preventive healthcare",
            "Caraka Samhita, Susruta Samhita, Ashtangahrdaya and medicinal plants"
        ])
    ]
]
