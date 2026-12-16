import 'package:material_ui/material_ui.dart';

import '../models/dental_service.dart';
import '../models/doctor.dart';
import '../models/patient.dart';

// Everything in this file is fictional demo data. No real patients.

const appName = 'BrightSmile Practice';
const clinicName = 'BrightSmile Dental Care';
const clinicShortName = 'BrightSmile';
const clinicTagline = 'Gentle, modern dental care';
const clinicAddress = 'Shop 4, Palm Grove Arcade, Koregaon Park, Pune 411001';
const clinicHours = [
  ('Mon – Fri', '9:00 AM – 8:00 PM'),
  ('Saturday', '9:00 AM – 2:00 PM'),
  ('Sunday', 'Closed'),
];

const dentist = Doctor(
  name: 'Dr. Ananya Kulkarni',
  credentials: 'BDS, MDS (Prosthodontics)',
  specialty: 'Dentist & Prosthodontist',
  experienceYears: 12,
  rating: 4.9,
  reviewCount: 486,
  patientsTreated: '8k+',
  bio: 'Dr. Ananya believes a dental visit should feel calm, not scary. '
      'She combines gentle, pain-aware techniques with modern digital '
      'dentistry, from routine check-ups to complete smile makeovers.',
  qualifications: [
    'BDS, Government Dental College, Mumbai',
    'MDS in Prosthodontics, Manipal University',
    'Certified in Clear Aligner Therapy',
  ],
  languages: ['English', 'Hindi', 'Marathi'],
);

const demoPin = '2468';
const chairCount = 2;

const _checkupFaqs = [
  FaqItem(
    'How often should I get a check-up?',
    'Every 6 months is ideal for most adults and children.',
  ),
  FaqItem(
    'Does it hurt?',
    'No. A check-up is a gentle examination with no drilling.',
  ),
];

const dentalServices = [
  DentalService(
    id: 1,
    name: 'Consultation & Check-up',
    category: ServiceCategory.general,
    icon: Icons.medical_information_outlined,
    summary: 'Full oral exam, digital X-ray review and a care plan.',
    description: 'A thorough examination of your teeth, gums and bite. '
        'We check for cavities, gum health and early warning signs, then '
        'walk you through a clear, no-pressure treatment plan.',
    durationMinutes: 30,
    price: 500,
    priceRange: '₹500 – ₹800',
    steps: [
      'Quick chat about your concerns and medical history',
      'Gentle examination of teeth, gums and bite',
      'Digital X-ray if needed',
      'Personalised care plan with costs explained',
    ],
    faqs: _checkupFaqs,
    popular: true,
  ),
  DentalService(
    id: 2,
    name: 'Teeth Cleaning',
    category: ServiceCategory.general,
    icon: Icons.clean_hands_outlined,
    summary: 'Scaling & polishing to remove plaque, tartar and stains.',
    description: 'Professional scaling removes hardened tartar that brushing '
        'cannot, followed by polishing for a smooth, fresh finish. It keeps '
        'gums healthy and prevents bad breath.',
    durationMinutes: 45,
    price: 1200,
    priceRange: '₹1,200 – ₹2,000',
    steps: [
      'Check of gum health',
      'Ultrasonic scaling to remove tartar',
      'Polishing to remove surface stains',
      'Tips for home care',
    ],
    faqs: [
      FaqItem(
        'Will cleaning make my teeth weak?',
        'No. Scaling only removes deposits; it does not affect the enamel.',
      ),
      FaqItem(
        'How often should I get it done?',
        'Every 6 to 12 months, depending on your gum health.',
      ),
    ],
    popular: true,
  ),
  DentalService(
    id: 3,
    name: 'Teeth Whitening',
    category: ServiceCategory.cosmetic,
    icon: Icons.auto_awesome_rounded,
    summary: 'In-clinic whitening for a brighter smile in one visit.',
    description: 'A safe, dentist-supervised whitening gel lightens stains '
        'from coffee, tea and age. Most patients see a visibly brighter '
        'smile in a single session.',
    durationMinutes: 60,
    price: 6000,
    priceRange: '₹6,000 – ₹12,000',
    steps: [
      'Shade check and photos',
      'Gums protected with a soft barrier',
      'Whitening gel applied and activated',
      'Final shade comparison and aftercare tips',
    ],
    faqs: [
      FaqItem(
        'Is whitening safe?',
        'Yes, when done under supervision. Some temporary sensitivity is normal.',
      ),
      FaqItem(
        'How long do results last?',
        'Typically 1 to 2 years with good habits.',
      ),
    ],
  ),
  DentalService(
    id: 4,
    name: 'Fillings',
    category: ServiceCategory.general,
    icon: Icons.healing_outlined,
    summary: 'Tooth-coloured fillings that repair cavities invisibly.',
    description: 'Decay is gently removed and the tooth is restored with a '
        'tooth-coloured composite that blends in with your natural teeth.',
    durationMinutes: 45,
    price: 1500,
    priceRange: '₹1,500 – ₹3,000',
    steps: [
      'Local anaesthetic if needed',
      'Decay removed and tooth cleaned',
      'Composite filling placed in layers',
      'Shaped and polished to match your bite',
    ],
    faqs: [
      FaqItem(
        'Can I eat after a filling?',
        'Yes, composite fillings set immediately.',
      ),
      FaqItem(
        'How long do fillings last?',
        'Usually 7 to 10 years with good care.',
      ),
    ],
  ),
  DentalService(
    id: 5,
    name: 'Root Canal Treatment',
    category: ServiceCategory.general,
    icon: Icons.health_and_safety_outlined,
    summary: 'Save an infected tooth with a gentle, modern RCT.',
    description: 'Infected pulp is removed, the canals are cleaned and '
        'sealed, and the tooth is protected so you can keep your natural '
        'tooth instead of losing it.',
    durationMinutes: 90,
    price: 5000,
    priceRange: '₹5,000 – ₹8,000',
    steps: [
      'X-ray to assess the infection',
      'Tooth numbed for a painless procedure',
      'Canals cleaned, shaped and sealed',
      'Temporary filling, then a crown if advised',
    ],
    faqs: [
      FaqItem(
        'Is a root canal painful?',
        'Modern techniques make it feel similar to getting a filling.',
      ),
      FaqItem(
        'How many visits does it take?',
        'Usually one or two visits.',
      ),
    ],
  ),
  DentalService(
    id: 6,
    name: 'Braces & Clear Aligners',
    category: ServiceCategory.orthodontics,
    icon: Icons.straighten_rounded,
    summary: 'Straighten teeth with braces or near-invisible aligners.',
    description: 'We assess your bite and recommend metal, ceramic braces or '
        'clear aligners. You will see a digital preview of your new smile '
        'before you start.',
    durationMinutes: 45,
    price: 1000,
    priceRange: '₹35,000 – ₹1,50,000 (full treatment)',
    steps: [
      'Orthodontic consultation and photos',
      'Digital scan of your teeth',
      'Preview of your expected result',
      'Treatment plan, timeline and payment options',
    ],
    faqs: [
      FaqItem(
        'How long does treatment take?',
        'Most cases take 9 to 18 months.',
      ),
      FaqItem(
        'Are aligners visible?',
        'They are nearly invisible and can be removed to eat.',
      ),
    ],
  ),
  DentalService(
    id: 7,
    name: 'Dental Implants',
    category: ServiceCategory.surgery,
    icon: Icons.architecture_rounded,
    summary: 'Permanent, natural-looking replacement for missing teeth.',
    description: 'A titanium implant replaces the root of a missing tooth '
        'and is topped with a custom crown that looks, feels and works like '
        'a natural tooth.',
    durationMinutes: 60,
    price: 2000,
    priceRange: '₹25,000 – ₹45,000 per implant',
    steps: [
      'Consultation and 3D scan',
      'Implant placed under local anaesthesia',
      'Healing period of 2 to 3 months',
      'Custom crown fitted',
    ],
    faqs: [
      FaqItem(
        'Am I a candidate for implants?',
        'Most healthy adults are. We confirm with a scan.',
      ),
      FaqItem(
        'How long do implants last?',
        'With good care, they can last a lifetime.',
      ),
    ],
  ),
  DentalService(
    id: 8,
    name: 'Crowns & Bridges',
    category: ServiceCategory.cosmetic,
    icon: Icons.workspace_premium_outlined,
    summary: 'Restore damaged or missing teeth with custom crowns.',
    description: 'Ceramic or zirconia crowns protect weak teeth, and bridges '
        'replace missing ones, both colour-matched to your smile.',
    durationMinutes: 60,
    price: 4500,
    priceRange: '₹4,500 – ₹15,000 per tooth',
    steps: [
      'Tooth prepared and shade selected',
      'Digital impression taken',
      'Temporary crown placed',
      'Final crown fitted in the next visit',
    ],
    faqs: [
      FaqItem(
        'Which crown material is best?',
        'Zirconia is strong and natural-looking; we help you choose.',
      ),
      FaqItem(
        'Will it look natural?',
        'Yes, crowns are colour-matched to your teeth.',
      ),
    ],
  ),
  DentalService(
    id: 9,
    name: 'Tooth Extraction',
    category: ServiceCategory.surgery,
    icon: Icons.content_cut_rounded,
    summary: 'Gentle removal of damaged or wisdom teeth.',
    description: 'When a tooth cannot be saved, or a wisdom tooth is causing '
        'pain, we remove it gently with careful numbing and clear aftercare.',
    durationMinutes: 45,
    price: 1500,
    priceRange: '₹1,500 – ₹6,000',
    steps: [
      'X-ray to plan the extraction',
      'Area fully numbed',
      'Tooth gently removed',
      'Aftercare instructions and follow-up',
    ],
    faqs: [
      FaqItem(
        'How long is recovery?',
        'Most people feel normal within 2 to 3 days.',
      ),
      FaqItem(
        'Do wisdom teeth always need removal?',
        'Only if they cause pain, crowding or infection.',
      ),
    ],
  ),
  DentalService(
    id: 10,
    name: "Kids' Dentistry",
    category: ServiceCategory.kids,
    icon: Icons.child_care_outlined,
    summary: 'Friendly check-ups, fluoride and sealants for children.',
    description: 'A fun, fear-free visit for little ones: check-ups, '
        'fluoride treatment and sealants that protect growing teeth.',
    durationMinutes: 30,
    price: 600,
    priceRange: '₹600 – ₹1,500',
    steps: [
      'Meet-and-greet to make your child comfortable',
      'Gentle check-up and cleaning',
      'Fluoride or sealants if needed',
      'Brushing tips for parents',
    ],
    faqs: [
      FaqItem(
        'When should my child first visit?',
        'By their first birthday, or when the first tooth appears.',
      ),
      FaqItem(
        'Are sealants safe?',
        'Yes, they are a thin protective coating on the chewing surfaces.',
      ),
    ],
    popular: true,
  ),
];

class SlotGroup {
  const SlotGroup(this.label, this.icon, this.slots);

  final String label;
  final IconData icon;
  final List<TimeOfDay> slots;
}

const slotGroups = [
  SlotGroup('Morning', Icons.wb_twilight_rounded, [
    TimeOfDay(hour: 9, minute: 0),
    TimeOfDay(hour: 9, minute: 30),
    TimeOfDay(hour: 10, minute: 0),
    TimeOfDay(hour: 10, minute: 30),
    TimeOfDay(hour: 11, minute: 0),
    TimeOfDay(hour: 11, minute: 30),
  ]),
  SlotGroup('Afternoon', Icons.wb_sunny_outlined, [
    TimeOfDay(hour: 12, minute: 0),
    TimeOfDay(hour: 12, minute: 30),
    TimeOfDay(hour: 14, minute: 0),
    TimeOfDay(hour: 14, minute: 30),
    TimeOfDay(hour: 15, minute: 0),
    TimeOfDay(hour: 15, minute: 30),
  ]),
  SlotGroup('Evening', Icons.nights_stay_outlined, [
    TimeOfDay(hour: 17, minute: 0),
    TimeOfDay(hour: 17, minute: 30),
    TimeOfDay(hour: 18, minute: 0),
    TimeOfDay(hour: 18, minute: 30),
    TimeOfDay(hour: 19, minute: 0),
    TimeOfDay(hour: 19, minute: 30),
  ]),
];

DentalService serviceById(int id) =>
    dentalServices.firstWhere((s) => s.id == id);

/// Fictional patients. Phone numbers use the reserved 98765 demo range.
final demoPatients = [
  for (final (i, p) in _patientSeeds.indexed)
    Patient(
      id: i + 1,
      name: p.name,
      gender: p.gender,
      dateOfBirth: DateTime(p.born, (i * 5) % 12 + 1, (i * 7) % 27 + 1),
      phone: '+91 98765 ${(43100 + i * 37).toString().padLeft(5, '0')}',
      email: '${p.name.split(' ').first.toLowerCase()}@example.com',
      alerts: p.alerts,
    ),
];

const _patientSeeds = [
  (
    name: 'Priya Sharma',
    gender: 'Female',
    born: 1988,
    alerts: ['Allergic to penicillin']
  ),
  (name: 'Aarav Mehta', gender: 'Male', born: 2008, alerts: <String>[]),
  (
    name: 'Rajesh Iyer',
    gender: 'Male',
    born: 1966,
    alerts: ['Diabetic (Type 2)', 'On blood thinners']
  ),
  (name: 'Sneha Patil', gender: 'Female', born: 1992, alerts: <String>[]),
  (
    name: 'Vikram Singh',
    gender: 'Male',
    born: 1979,
    alerts: ['High blood pressure']
  ),
  (name: 'Ananya Rao', gender: 'Female', born: 1995, alerts: <String>[]),
  (name: 'Karan Malhotra', gender: 'Male', born: 1985, alerts: <String>[]),
  (
    name: 'Meera Nair',
    gender: 'Female',
    born: 1972,
    alerts: ['Allergic to latex']
  ),
  (name: 'Rohan Deshpande', gender: 'Male', born: 1999, alerts: <String>[]),
  (name: 'Isha Kapoor', gender: 'Female', born: 2016, alerts: <String>[]),
  (
    name: 'Suresh Kumar',
    gender: 'Male',
    born: 1958,
    alerts: ['Heart condition: inform before anaesthesia']
  ),
  (
    name: 'Neha Joshi',
    gender: 'Female',
    born: 1990,
    alerts: ['Pregnant (2nd trimester)']
  ),
  (name: 'Arjun Reddy', gender: 'Male', born: 1987, alerts: <String>[]),
  (name: 'Kavya Menon', gender: 'Female', born: 2018, alerts: <String>[]),
  (name: 'Farhan Shaikh', gender: 'Male', born: 1983, alerts: <String>[]),
  (name: 'Pooja Gupta', gender: 'Female', born: 1976, alerts: ['Asthma']),
  (name: 'Aditya Kulkarni', gender: 'Male', born: 2001, alerts: <String>[]),
  (name: 'Divya Pillai', gender: 'Female', born: 1969, alerts: <String>[]),
  (
    name: 'Manish Agarwal',
    gender: 'Male',
    born: 1974,
    alerts: ['Allergic to ibuprofen']
  ),
  (name: 'Riya Banerjee', gender: 'Female', born: 1997, alerts: <String>[]),
  (name: 'Sameer Khan', gender: 'Male', born: 1991, alerts: <String>[]),
  (
    name: 'Lakshmi Venkat',
    gender: 'Female',
    born: 1961,
    alerts: ['Diabetic (Type 2)']
  ),
  (name: 'Nikhil Bhatt', gender: 'Male', born: 2012, alerts: <String>[]),
  (name: 'Tanvi Chavan', gender: 'Female', born: 1994, alerts: <String>[]),
  (name: 'Yash Thakur', gender: 'Male', born: 2019, alerts: <String>[]),
  (
    name: 'Aditi Saxena',
    gender: 'Female',
    born: 1986,
    alerts: ['Allergic to penicillin']
  ),
  (name: 'Gaurav Jain', gender: 'Male', born: 1980, alerts: <String>[]),
  (name: 'Shreya Das', gender: 'Female', born: 2003, alerts: <String>[]),
];

/// Patients 24–28 have never visited: they are the "New" patients.
const firstNewPatientId = 24;

/// Multi-sitting treatments. Offsets are days from today.
const treatmentPlanSeeds = [
  (
    patientId: 1,
    serviceId: 5,
    title: 'Root canal, lower left molar',
    total: 3,
    past: [-7],
    future: [7]
  ),
  (
    patientId: 2,
    serviceId: 6,
    title: 'Clear aligner therapy',
    total: 8,
    past: [-150, -120, -90, -60, -30],
    future: [28]
  ),
  (
    patientId: 3,
    serviceId: 7,
    title: 'Implant, upper right premolar',
    total: 3,
    past: [-80],
    future: [21]
  ),
  (
    patientId: 4,
    serviceId: 8,
    title: 'Zirconia crown, lower molar',
    total: 2,
    past: [-10],
    future: [4]
  ),
  (
    patientId: 5,
    serviceId: 5,
    title: 'Root canal, upper incisor',
    total: 3,
    past: [-20, -13],
    future: [3]
  ),
];

/// Today's handcrafted list: (slot index, patient, service, concern).
/// Slot indexes follow [slotGroups] (0 = 9:00 AM, 8 = 2:00 PM, 12 = 5:00 PM).
const todaySeeds = [
  (slot: 0, patientId: 6, serviceId: 2, concern: 'Stains from tea and coffee'),
  (slot: 2, patientId: 1, serviceId: 5, concern: null),
  (
    slot: 5,
    patientId: 24,
    serviceId: 1,
    concern: 'Pain while chewing on the right side'
  ),
  (slot: 6, patientId: 9, serviceId: 4, concern: 'Sensitivity to cold'),
  (slot: 8, patientId: 2, serviceId: 6, concern: null),
  (slot: 10, patientId: 25, serviceId: 10, concern: 'First dental visit'),
  (slot: 11, patientId: 18, serviceId: 1, concern: 'Bleeding gums'),
  (
    slot: 12,
    patientId: 12,
    serviceId: 3,
    concern: 'Wants a brighter smile for a wedding'
  ),
  (slot: 14, patientId: 3, serviceId: 7, concern: null),
  (slot: 16, patientId: 15, serviceId: 9, concern: 'Wisdom tooth pain'),
];

/// Today's entry (by patient) that was cancelled, and one that didn't turn up.
const todayCancelledPatientId = 15;
const todayNoShowPatientId = 24;

const demoConcerns = [
  'Routine check-up',
  'Sensitivity to cold drinks',
  'Bleeding gums while brushing',
  'Tooth pain at night',
  'Chipped front tooth',
  'Bad breath',
  'Yellow stains',
  'Food getting stuck between teeth',
];

const demoNotes = [
  'Healthy gums. Advised flossing daily.',
  'Mild plaque removed. Review in 6 months.',
  'Composite filling done on 36. No sensitivity.',
  'Patient comfortable. No complications.',
  'Advised soft diet for 24 hours.',
  'X-ray taken. Early decay on 46, monitor.',
];
