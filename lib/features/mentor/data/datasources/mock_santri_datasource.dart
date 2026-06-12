import '../../../auth/data/models/user_model.dart';
import '../../data/models/santri_model.dart';

class MockSantriDataSource {
  final List<UserModel> users = [
    UserModel(
      id: '1',
      name: 'Admin Pusat',
      email: 'admin@smartsantren.id',
      role: UserRole.admin,
      personalia: {'gender': 'L'},
    ),
    UserModel(
      id: '101',
      name: 'Admin Akademik',
      email: 'akademik@smartsantren.id',
      role: UserRole.admin,
      personalia: {'gender': 'L'},
    ),

    // 20 Mentors (Ustadz & Ustadzah)
    UserModel(
      id: '201',
      name: 'Ust. Ahmad Hidayat',
      email: 'ahmad@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'L'},
    ),
    UserModel(
      id: '202',
      name: 'Usth. Siti Aminah',
      email: 'siti@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'P'},
    ),
    UserModel(
      id: '203',
      name: 'Ust. Mansur',
      email: 'mansur@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'L'},
    ),
    UserModel(
      id: '204',
      name: 'Usth. Khodijah',
      email: 'khodijah@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'P'},
    ),
    UserModel(
      id: '205',
      name: 'Ust. Yusuf',
      email: 'yusuf@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'L'},
    ),
    UserModel(
      id: '206',
      name: 'Usth. Aisyah',
      email: 'aisyah@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'P'},
    ),
    UserModel(
      id: '207',
      name: 'Ust. Zulkifli',
      email: 'zulkifli@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'L'},
    ),
    UserModel(
      id: '208',
      name: 'Usth. Fatimah',
      email: 'fatimah@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'P'},
    ),
    UserModel(
      id: '209',
      name: 'Ust. Lukman',
      email: 'lukman@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'L'},
    ),
    UserModel(
      id: '210',
      name: 'Usth. Maryam',
      email: 'maryam@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'P'},
    ),
    UserModel(
      id: '211',
      name: 'Ust. Sulaiman',
      email: 'sulaiman@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'L'},
    ),
    UserModel(
      id: '212',
      name: 'Usth. Zainab',
      email: 'zainab@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'P'},
    ),
    UserModel(
      id: '213',
      name: 'Ust. Muawiyah',
      email: 'muawiyah@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'L'},
    ),
    UserModel(
      id: '214',
      name: 'Usth. Ruqayyah',
      email: 'ruqayyah@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'P'},
    ),
    UserModel(
      id: '215',
      name: 'Ust. Khalid',
      email: 'khalid@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'L'},
    ),
    UserModel(
      id: '216',
      name: 'Usth. Ummu Kulsum',
      email: 'ummu@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'P'},
    ),
    UserModel(
      id: '217',
      name: 'Ust. Hamzah',
      email: 'hamzah@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'L'},
    ),
    UserModel(
      id: '218',
      name: 'Usth. Safiyyah',
      email: 'safiyyah@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'P'},
    ),
    UserModel(
      id: '219',
      name: 'Ust. Bilal',
      email: 'bilal@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'L'},
    ),
    UserModel(
      id: '220',
      name: 'Usth. Juwairiyah',
      email: 'juwairiyah@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'P'},
    ),
    UserModel(
      id: '999',
      name: 'Admin Demo',
      email: 'demo_admin@smartsantren.id',
      role: UserRole.admin,
      personalia: {'gender': 'L'},
    ),
    UserModel(
      id: '888',
      name: 'Mentor Demo',
      email: 'demo_mentor@smartsantren.id',
      role: UserRole.mentor,
      personalia: {'gender': 'L'},
    ),

    UserModel(
      id: '3',
      name: 'Ahmad Syafiq',
      email: 'santri@smartsantren.id',
      role: UserRole.santri,
      personalia: {'gender': 'L', 'santriId': 'S001'},
    ),
  ];

  final List<SantriModel> santris = [
    // 30 Santri for Ust. Ahmad Hidayat (ID: 201)
    ...List.generate(30, (index) {
      final idNum = index + 1;
      final id = 'S${idNum.toString().padLeft(3, '0')}';
      final names = [
        'Ahmad Syafiq',
        'Budi Santoso',
        'Cahyo Utomo',
        'Dedi Kurniawan',
        'Eko Sulistyo',
        'Fajar Ramadhan',
        'Gani Perkasa',
        'Hadi Wijaya',
        'Indra Jaya',
        'Joko Susilo',
        'Kurnia Fitriani',
        'Laila Sari',
        'Mawar Melati',
        'Nanang Kosim',
        'Opik Hidayat',
        'Putri Malu',
        'Qosim Amin',
        'Rani Sofia',
        'Samsul Arifin',
        'Taufik Ismail',
        'Umar Bakri',
        'Vina Panduwinata',
        'Wawan Gunawan',
        'Ximenes Jhon',
        'Yusuf Mansur',
        'Zaki Mubarak',
        'Aris Munandar',
        'Bagus Putra',
        'Citra Kirana',
        'Dian Sastro',
      ];
      final name = index < names.length ? names[index] : 'Santri ${index + 1}';
      const femaleNames = {
        'Kurnia Fitriani',
        'Laila Sari',
        'Mawar Melati',
        'Putri Malu',
        'Rani Sofia',
        'Vina Panduwinata',
        'Citra Kirana',
        'Dian Sastro',
      };
      return SantriModel(
        id: id,
        name: name,
        progressList: [
          SurahProgress(surahName: "An-Naba'", completedAyahs: 10 + index),
        ],
        history: [],
        photoUrl:
            'https://ui-avatars.com/api/?name=${name.replaceAll(' ', '+')}&background=random',
        mentorId: '201',
        personalia: {
          'gender': femaleNames.contains(name) ? 'P' : 'L',
          'tahunMasuk': '2023',
          'pob': 'Semarang',
          'dob': '01/01/2010',
        },
      );
    }),

    // Additional Unassigned Santri
    SantriModel(
      id: 'S031',
      name: 'Bima Sakti',
      progressList: [SurahProgress(surahName: "Al-Kahf", completedAyahs: 110)],
      history: [],
      photoUrl: 'https://ui-avatars.com/api/?name=Bima+Sakti',
      mentorId: null,
      personalia: {
        'gender': 'L',
        'tahunMasuk': '2023',
        'pob': 'Sukoharjo',
        'dob': '17/08/2010',
      },
    ),
    SantriModel(
      id: 'S032',
      name: 'Citra Lestari',
      progressList: [SurahProgress(surahName: "Maryam", completedAyahs: 98)],
      history: [],
      photoUrl: 'https://ui-avatars.com/api/?name=Citra+Lestari',
      mentorId: null,
      personalia: {
        'gender': 'P',
        'tahunMasuk': '2023',
        'pob': 'Wonogiri',
        'dob': '01/01/2011',
      },
    ),
    SantriModel(
      id: 'S035',
      name: 'Irfan Hakim',
      progressList: [SurahProgress(surahName: "Al-Mulk", completedAyahs: 15)],
      history: [],
      photoUrl: 'https://ui-avatars.com/api/?name=Irfan+Hakim',
      mentorId: '888',
      personalia: {'gender': 'L', 'tahunMasuk': '2024'},
    ),
    SantriModel(
      id: 'S036',
      name: 'Siti Badriah',
      progressList: [SurahProgress(surahName: "Luqman", completedAyahs: 22)],
      history: [],
      photoUrl: 'https://ui-avatars.com/api/?name=Siti+Badriah',
      mentorId: '888',
      personalia: {'gender': 'P', 'tahunMasuk': '2024'},
    ),
  ];
}
