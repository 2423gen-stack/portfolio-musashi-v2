export interface SectionData {
  id: string;
  kanji: string;
  bookTitle: string;
  subtitle: string;
  coreConcept: string;
  philosophyAnalogy: string;
  engineeringApplication: string;
}

export const GORIN_SECTIONS: SectionData[] = [
  {
    id: 'ground',
    kanji: '地',
    bookTitle: 'The Book of Ground',
    subtitle: 'Foundations, Philosophy, and Architecture',
    coreConcept:
      'Mastering the overarching landscape, core principles, and essential foundations of the craft before engaging in execution.',
    philosophyAnalogy:
      "Drawing a parallel to the master builder overseeing a frame's erection, this section articulates the governing principles underlying all creation: discerning raw materials, mastering one's tools, and formulating a deliberate blueprint.",
    engineeringApplication:
      'Relentless commitment to fundamentals, structural execution of system architecture, and the overarching philosophy that governs sound design.',
  },
  {
    id: 'water',
    kanji: '水',
    bookTitle: 'The Book of Water',
    subtitle: 'Mindset, Adaptability, and Fluid Execution',
    coreConcept:
      'Cultivating mental clarity and physical stance while mastering the fundamental lines of engagement.',
    philosophyAnalogy:
      'Water conforms effortlessly to any vessel, square or round, existing seamlessly as a single drop or a vast ocean. This section preaches absolute freedom from rigid preconceptions—a mindset that shapes itself dynamically to any circumstance.',
    engineeringApplication:
      'Architectural fluidity through clean and modular design, unyielding adaptability across environments, and the flawless, effortless execution of code.',
  },
  {
    id: 'fire',
    kanji: '火',
    bookTitle: 'The Book of Fire',
    subtitle: 'Strategy, Momentum, and Decisive Action',
    coreConcept:
      'Commanding combat dynamics, controlling distance and tempo, and seizing the initiative through preemptive strategy.',
    philosophyAnalogy:
      'Perceiving subtle shifts in the tide and capitalizing on an adversary’s hesitation with swift, unyielding momentum. This section dictates the seamless transition from stillness to fierce action—relentlessly seizing control of the battlefield.',
    engineeringApplication:
      'Aggressive execution and product deployment, rapid decision-making under high-concurrency pressure, maximizing throughput performance, and decisively eliminating operational bottlenecks.',
  },
  {
    id: 'wind',
    kanji: '風',
    bookTitle: 'The Book of Wind',
    subtitle: 'Perspective, Critique, and Essentialism',
    coreConcept:
      'Objective analysis of rival disciplines and critical awareness to eliminate unnecessary ornamentation.',
    philosophyAnalogy:
      'Dissecting the strengths and flaws of external traditions to reveal one’s own biases. This section rejects hollow formalisms—such as overly elaborate forms or excessively heavy blades—advocating a return to pure, unencumbered truth.',
    engineeringApplication:
      'An antithesis to bloated frameworks and complex legacy architectures, dispassionate analysis of industry trends, and the rigorous elimination of over-engineering and superfluous dependencies.',
  },
  {
    id: 'void',
    kanji: '空',
    bookTitle: 'The Book of Void',
    subtitle: 'Mastery, Transcendence, and the Absolute',
    coreConcept:
      'Reaching the ultimate horizon of the craft: liberating oneself from rigid form to operate in effortless, absolute presence.',
    philosophyAnalogy:
      '"Void" is not mere absence, but the mastery of all governing principles to the point where fixed doctrine is abandoned. It is the state of mushin (no-mind)—where victory and creation flow naturally, free from conscious attachment.',
    engineeringApplication:
      'The ultimate aesthetic of subtraction: invisible user experiences that feel as natural as breathing, absolute zero-dependency purity, and hyper-optimized architectures refined to their barest essence.',
  },
];

