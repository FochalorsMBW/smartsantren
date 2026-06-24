import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:smartsantren/core/access/access_cubit.dart';
import 'package:smartsantren/core/settings/settings_cubit.dart';
import 'package:smartsantren/core/services/secure_storage_service.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/app_theme.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_floating_bottom_nav.dart';
import 'package:smartsantren/core/widgets/solarium_input.dart';
import 'package:smartsantren/core/widgets/solarium_route.dart';
import 'package:smartsantren/core/widgets/solarium_state_widgets.dart';
import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/admin/presentation/pages/admin_mentor_slivers.dart';
import 'package:smartsantren/features/admin/presentation/registered_santri_directory_slivers.dart';
import 'package:smartsantren/features/admin/presentation/widgets/admin_dashboard_sections.dart';
import 'package:smartsantren/features/admin/presentation/widgets/admin_common_widgets.dart';
import 'package:smartsantren/features/admin/presentation/widgets/mentor_biodata_dialog.dart';
import 'package:smartsantren/features/auth/data/models/user_model.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';
import 'package:smartsantren/features/mentor/data/repositories/santri_repository_impl.dart';
import 'package:smartsantren/features/mentor/domain/entities/directory_models.dart';
import 'package:smartsantren/features/mentor/presentation/cubit/mentor_cubit.dart';
import 'package:smartsantren/features/mentor/presentation/pages/mentor_faq_page.dart';
import 'package:smartsantren/features/mentor/presentation/pages/santri_detail_page.dart';
import 'package:smartsantren/features/mentor/presentation/pages/mentor_penerimaan_slivers.dart';
import 'package:smartsantren/features/mentor/presentation/widgets/mentor_add_santri_dialog.dart';
import 'package:smartsantren/features/mentor/presentation/widgets/mentor_progress_dialog.dart';
import 'package:smartsantren/features/mentor/presentation/widgets/mentor_new_santri_dialog.dart';
import 'package:smartsantren/features/notifications/presentation/cubit/notification_cubit.dart';
import 'package:smartsantren/features/notifications/presentation/cubit/notification_state.dart';
import 'package:smartsantren/features/notifications/presentation/pages/notification_center_page.dart';
import 'package:smartsantren/features/notifications/presentation/widgets/notification_button.dart';
import 'package:smartsantren/features/notifications/presentation/widgets/notification_panel.dart';
import 'package:smartsantren/features/mentor/presentation/widgets/mentor_dashboard_sections.dart';
import 'package:smartsantren/features/santri/presentation/pages/all_surah_progress_page.dart';
import 'package:smartsantren/features/santri/presentation/widgets/santri_sholat_dialog.dart';
import 'package:smartsantren/features/santri/presentation/widgets/santri_tadarus_dialog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Surface tokens memakai controlled liquid glass', () {
    final darkAmbient = _alpha(AppColors.glassAmbient(true));
    final darkCard = _alpha(AppColors.glassCard(true));
    final darkPanel = _alpha(AppColors.glassPanel(true));
    final darkModal = _alpha(AppColors.glassModal(true));
    final darkControl = _alpha(AppColors.surfaceControl(true));

    expect(darkCard, inInclusiveRange(220, 230));
    expect(darkCard, lessThan(255));
    expect(darkCard, greaterThan(darkAmbient));
    expect(darkPanel, greaterThan(darkCard));
    expect(darkModal, greaterThan(darkPanel));
    expect(darkControl, greaterThan(darkCard));

    final lightAmbient = _alpha(AppColors.glassAmbient(false));
    final lightCard = _alpha(AppColors.glassCard(false));
    final lightPanel = _alpha(AppColors.glassPanel(false));
    final lightModal = _alpha(AppColors.glassModal(false));
    final lightControl = _alpha(AppColors.surfaceControl(false));

    expect(lightCard, inInclusiveRange(210, 220));
    expect(lightCard, lessThan(255));
    expect(lightCard, greaterThan(lightAmbient));
    expect(lightPanel, greaterThan(lightCard));
    expect(lightModal, greaterThan(lightPanel));
    expect(lightControl, greaterThan(lightCard));
  });

  test('Dark accent presets are raised to readable colors', () {
    const rawOcean = Color(0xFF0D47A1);
    final resolved = AppColors.readableAccent(rawOcean, true);

    expect(resolved, isNot(rawOcean));
    expect(HSLColor.fromColor(resolved).lightness, greaterThanOrEqualTo(0.58));
  });

  testWidgets('SolariumCard modal memakai token glass modal', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(AppTheme.deepGreen),
        home: const SolariumCard(
          glassVariant: SolariumGlassVariant.modal,
          child: SizedBox(width: 24, height: 24),
        ),
      ),
    );

    final modalContainer = find.byWidgetPredicate((widget) {
      if (widget is! Container || widget.decoration is! BoxDecoration) {
        return false;
      }
      final decoration = widget.decoration as BoxDecoration;
      return decoration.color == AppColors.glassModal(true);
    });

    expect(modalContainer, findsOneWidget);
  });

  testWidgets('pushSolariumPage uses Solarium page transition', (tester) async {
    final observer = _RecordingNavigatorObserver();

    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [observer],
        home: Builder(
          builder:
              (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed:
                        () => pushSolariumPage(
                          context,
                          const Scaffold(body: Text('Halaman Tujuan')),
                        ),
                    child: const Text('Buka'),
                  ),
                ),
              ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pump();

    final route = observer.lastPushed;
    expect(route, isA<SolariumPageRoute<dynamic>>());
    expect(
      (route as SolariumPageRoute<dynamic>).transitionDuration,
      const Duration(milliseconds: 280),
    );
  });

  testWidgets(
    'Mentor FAQ uses V1 approval copy without stale NIK or sync terms',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(AppTheme.deepGreen),
          home: Scaffold(
            body: MentorFaqPage(isDark: false, accentColor: AppTheme.deepGreen),
          ),
        ),
      );

      expect(find.textContaining('NIK'), findsNothing);
      expect(find.textContaining('di-acc'), findsNothing);
      expect(find.textContaining('sinkronisasi'), findsNothing);
      expect(find.textContaining('internet'), findsNothing);
      expect(find.textContaining('antrean Admin'), findsWidgets);
    },
  );

  testWidgets('Bottom nav clearance leaves safe space for curved nav', (
    tester,
  ) async {
    late double clearance;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            clearance = SolariumFloatingBottomNav.contentBottomClearance(
              context,
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(clearance, greaterThanOrEqualTo(119));
  });

  testWidgets('State scaffold menampilkan loading state Solarium', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(AppTheme.deepGreen),
        home: const SolariumStateScaffold(
          child: SolariumLoadingState(
            title: 'Menyiapkan dashboard santri',
            subtitle: 'Menyusun progres hafalan, tilawah, dan ibadah harian.',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Menyiapkan dashboard santri'), findsOneWidget);
    expect(find.textContaining('hafalan, tilawah'), findsOneWidget);
  });

  testWidgets('Edit personalia santri memakai field alamat terstruktur', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(AppTheme.deepGreen),
        home: Scaffold(
          body: AdminEditSheet(
            name: 'Ahmad Syafiq',
            accentColor: AppTheme.deepGreen,
            isDark: false,
            fields: const [
              AdminField(
                Icons.location_city_outlined,
                'Kabupaten/Kota',
                'Kota Padang',
                key: 'regency',
              ),
              AdminField(
                Icons.map_outlined,
                'Kecamatan',
                'Kuranji',
                key: 'district',
              ),
              AdminField(
                Icons.home_outlined,
                'Nagari/Kelurahan & Detail',
                'Lubuk Lintah',
                key: 'address_detail',
              ),
              AdminField(
                Icons.school_outlined,
                'Tahun Masuk',
                '2026',
                key: 'tahunMasuk',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Edit Personalia'), findsOneWidget);
    expect(find.text('Kabupaten/Kota'), findsOneWidget);
    expect(find.text('Kecamatan'), findsOneWidget);
    expect(find.text('Nagari/Kelurahan & Detail'), findsOneWidget);
    expect(find.text('Tahun Masuk'), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<String>), findsNWidgets(2));
  });

  testWidgets('Detail mentor menampilkan ID dan jumlah binaan', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(AppTheme.deepGreen),
        home: Scaffold(
          body: MentorBiodataDialog(
            mentor: UserModel(
              id: '888',
              name: 'Mentor Demo',
              email: 'mentor.demo@smartsantren.local',
              role: UserRole.mentor,
              personalia: {
                'gender': 'L',
                'status': 'Aktif',
                'mentorCode': 'M888',
                'whatsapp': '+6281299990000',
                'regency': 'Kota Padang',
                'district': 'Kuranji',
                'address_detail': 'Lubuk Lintah',
                'expertise': 'Tahfidz',
              },
            ),
            isDark: false,
            accentColor: AppTheme.deepGreen,
            santriCount: 2,
          ),
        ),
      ),
    );

    expect(find.text('Mentor Demo'), findsOneWidget);
    expect(find.text('M888'), findsNWidgets(2));
    expect(find.text('2 Santri'), findsOneWidget);
    expect(find.text('Kota Padang'), findsOneWidget);
    expect(find.text('Kuranji'), findsOneWidget);
  });

  testWidgets('Error state Solarium menampilkan aksi ulang', (tester) async {
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(AppTheme.deepGreen),
        home: SolariumStateScaffold(
          child: SolariumErrorState(
            title: 'Dashboard santri belum bisa dimuat',
            subtitle: 'Data santri tidak ditemukan.',
            actionLabel: 'Muat ulang',
            onAction: () {
              retried = true;
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Dashboard santri belum bisa dimuat'), findsOneWidget);
    expect(find.text('Data santri tidak ditemukan.'), findsOneWidget);
    expect(find.text('Muat ulang'), findsOneWidget);
    await tester.tap(find.text('Muat ulang'));
    await tester.pump();
    expect(retried, isTrue);
  });

  test('NotificationCubit menyimpan aktivitas lokal', () async {
    final cubit = NotificationCubit();
    addTearDown(cubit.close);

    await cubit.loadNotifications();
    expect((cubit.state as NotificationLoaded).items, isEmpty);

    await cubit.addNotification(
      title: 'Mentor Baru Terdaftar',
      body: 'Ust. Ahmad telah berhasil terdaftar sebagai mentor.',
    );

    final afterAdd = cubit.state as NotificationLoaded;
    expect(afterAdd.items, hasLength(1));
    expect(afterAdd.unreadCount, 1);

    final reloaded = NotificationCubit();
    addTearDown(reloaded.close);
    await reloaded.loadNotifications();
    expect((reloaded.state as NotificationLoaded).items, hasLength(1));

    await reloaded.markRead(
      (reloaded.state as NotificationLoaded).items.first.id,
    );
    expect((reloaded.state as NotificationLoaded).unreadCount, 0);
    await reloaded.addNotification(
      title: 'Santri Baru Terdaftar',
      body: 'Ahmad Syafiq telah berhasil terdaftar sebagai santri.',
    );
    expect((reloaded.state as NotificationLoaded).unreadCount, 1);
    await reloaded.markAllRead();
    expect((reloaded.state as NotificationLoaded).unreadCount, 0);

    final reloadedAgain = NotificationCubit();
    addTearDown(reloadedAgain.close);
    await reloadedAgain.loadNotifications();
    expect((reloadedAgain.state as NotificationLoaded).items, hasLength(2));
    expect((reloadedAgain.state as NotificationLoaded).unreadCount, 0);
  });

  test(
    'NotificationCubit menjaga tipe event dan membatasi inbox lokal',
    () async {
      final cubit = NotificationCubit();
      addTearDown(cubit.close);

      await cubit.loadNotifications();

      final types = [
        'assignment',
        'registration',
        'ibadah',
        'setoran',
        'system',
      ];
      for (var i = 0; i < NotificationCubit.maxStoredItems + 5; i++) {
        await cubit.addNotification(
          type: types[i % types.length],
          title: 'Aktivitas $i',
          body: 'Event coverage $i',
        );
      }
      await cubit.addNotification(
        type: 'unknown-event',
        title: 'Aktivitas Unknown',
        body: 'Unknown type harus menjadi system.',
      );

      final loaded = cubit.state as NotificationLoaded;
      expect(loaded.items, hasLength(NotificationCubit.maxStoredItems));
      expect(loaded.items.first.title, 'Aktivitas Unknown');
      expect(loaded.items.first.type, 'system');
      expect(
        loaded.items.map((item) => item.type).toSet(),
        everyElement(isIn(NotificationItem.validTypes)),
      );
      expect(
        loaded.items.map((item) => item.title),
        isNot(contains('Aktivitas 0')),
      );

      final reloaded = NotificationCubit();
      addTearDown(reloaded.close);
      await reloaded.loadNotifications();

      final reloadedState = reloaded.state as NotificationLoaded;
      expect(reloadedState.items, hasLength(NotificationCubit.maxStoredItems));
      expect(reloadedState.items.first.title, 'Aktivitas Unknown');
      expect(reloadedState.items.first.type, 'system');
    },
  );

  testWidgets('Notification panel memakai empty state Solarium', (
    tester,
  ) async {
    final cubit =
        _TestNotificationCubit()..setState(const NotificationLoaded([]));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(AppTheme.deepGreen),
        home: Scaffold(
          body: BlocProvider<NotificationCubit>.value(
            value: cubit,
            child: const NotificationPanel(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Belum ada notifikasi aktivitas'), findsOneWidget);
    expect(find.textContaining('Aktivitas penting'), findsOneWidget);

    await cubit.close();
  });

  testWidgets(
    'Notification preference off hides badge and shows disabled state',
    (tester) async {
      final settingsCubit = SettingsCubit();
      await settingsCubit.loadSettings();
      await settingsCubit.toggleNotifications(false);
      final notificationCubit =
          _TestNotificationCubit()..setState(
            NotificationLoaded([
              NotificationItem(
                id: 'n1',
                title: 'Mentor Baru Terdaftar',
                body: 'Ust. Ahmad telah berhasil terdaftar sebagai mentor.',
                timestamp: DateTime(2026, 6, 5),
              ),
            ]),
          );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<SettingsCubit>.value(value: settingsCubit),
            BlocProvider<NotificationCubit>.value(value: notificationCubit),
          ],
          child: MaterialApp(
            theme: AppTheme.light(AppTheme.deepGreen),
            home: const Scaffold(
              body: Column(
                children: [
                  NotificationButton(),
                  Expanded(child: NotificationPanel()),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text('1'), findsNothing);
      expect(find.text('Notifikasi aktivitas nonaktif'), findsWidgets);
      expect(find.text('Mentor Baru Terdaftar'), findsNothing);
      expect(find.textContaining('Aktivitas tetap dicatat'), findsOneWidget);

      await notificationCubit.close();
      await settingsCubit.close();
    },
  );

  testWidgets('Notification button opens activity sheet on mobile', (
    tester,
  ) async {
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 706));

    final settingsCubit = SettingsCubit();
    await settingsCubit.loadSettings();
    final notificationCubit =
        _TestNotificationCubit()..setState(
          NotificationLoaded([
            NotificationItem(
              id: 'n1',
              type: 'registration',
              title: 'Mentor Baru Terdaftar',
              body: 'Ust. Ahmad telah berhasil terdaftar sebagai mentor.',
              timestamp: DateTime(2026, 6, 5),
            ),
          ]),
        );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<SettingsCubit>.value(value: settingsCubit),
          BlocProvider<NotificationCubit>.value(value: notificationCubit),
        ],
        child: MaterialApp(
          theme: AppTheme.light(AppTheme.deepGreen),
          home: const Scaffold(body: Center(child: NotificationButton())),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Notifikasi Aktivitas'), findsOneWidget);
    expect(find.text('Mentor Baru Terdaftar'), findsOneWidget);

    await notificationCubit.close();
    await settingsCubit.close();
  });

  testWidgets(
    'Notification panel membatasi preview dan membuka riwayat aktivitas',
    (tester) async {
      var opened = false;
      final notificationCubit =
          _TestNotificationCubit()..setState(
            NotificationLoaded([
              for (var i = 0; i < 7; i++)
                NotificationItem(
                  id: 'n$i',
                  type: i.isEven ? 'registration' : 'setoran',
                  title: 'Aktivitas Panel $i',
                  body: 'Ringkasan aktivitas $i',
                  timestamp: DateTime(2026, 6, 9, 12 - i),
                ),
            ]),
          );

      await tester.pumpWidget(
        BlocProvider<NotificationCubit>.value(
          value: notificationCubit,
          child: MaterialApp(
            theme: AppTheme.light(AppTheme.deepGreen),
            home: Scaffold(
              body: Center(
                child: NotificationPanel(
                  onOpenAll: () {
                    opened = true;
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text('Lihat semua'), findsOneWidget);
      expect(find.text('Aktivitas Panel 0'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Aktivitas Panel 4'),
        80,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      expect(find.text('Aktivitas Panel 4'), findsOneWidget);
      expect(find.text('Aktivitas Panel 5'), findsNothing);

      await tester.tap(find.text('Lihat semua'));
      await tester.pump();
      expect(opened, isTrue);

      await notificationCubit.close();
    },
  );

  testWidgets(
    'Riwayat Aktivitas mendukung search filter grouping dan mark all read',
    (tester) async {
      final settingsCubit = SettingsCubit();
      await settingsCubit.loadSettings();
      final now = DateTime.now();
      final notificationCubit =
          _TestNotificationCubit()..setState(
            NotificationLoaded([
              NotificationItem(
                id: 'today-setoran',
                type: 'setoran',
                title: 'Setoran Baru Dicatat',
                body: 'Ahmad menyetor Al-Mulk',
                timestamp: now,
              ),
              NotificationItem(
                id: 'yesterday-registration',
                type: 'registration',
                title: 'Pendaftaran Mentor',
                body: 'Ustadz baru masuk antrean.',
                timestamp: now.subtract(const Duration(days: 1)),
                isRead: true,
              ),
              NotificationItem(
                id: 'week-ibadah',
                type: 'ibadah',
                title: 'Catatan Tilawah',
                body: 'Maryam sudah mengisi catatan.',
                timestamp: now.subtract(const Duration(days: 3)),
              ),
              NotificationItem(
                id: 'month-system',
                type: 'system',
                title: 'Mode Perawatan',
                body: 'Sistem masuk mode perawatan lokal.',
                timestamp: now.subtract(const Duration(days: 15)),
                isRead: true,
              ),
            ]),
          );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<SettingsCubit>.value(value: settingsCubit),
            BlocProvider<NotificationCubit>.value(value: notificationCubit),
          ],
          child: MaterialApp(
            theme: AppTheme.light(AppTheme.deepGreen),
            home: const NotificationCenterPage(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text('Riwayat Aktivitas'), findsOneWidget);
      expect(find.text('Hari ini'), findsOneWidget);
      expect(find.text('Kemarin'), findsOneWidget);
      expect(find.text('7 hari terakhir'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('30 hari terakhir'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      expect(find.text('30 hari terakhir'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byType(TextField),
        -220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'Ahmad');
      await tester.pump();
      expect(find.text('Setoran Baru Dicatat'), findsOneWidget);
      expect(find.text('Pendaftaran Mentor'), findsNothing);

      await tester.enterText(find.byType(TextField), '');
      await tester.pump();
      final setoranChip = find.widgetWithText(ChoiceChip, 'Setoran');
      await tester.ensureVisible(setoranChip);
      await tester.pump();
      await tester.tap(setoranChip);
      await tester.pump();
      expect(find.text('Setoran Baru Dicatat'), findsOneWidget);
      expect(find.text('Catatan Tilawah'), findsNothing);

      final unreadChip = find.widgetWithText(ChoiceChip, 'Belum dibaca');
      await tester.ensureVisible(unreadChip);
      await tester.pump();
      await tester.tap(unreadChip);
      await tester.pump();
      expect(find.text('Setoran Baru Dicatat'), findsOneWidget);
      expect(find.text('Mode Perawatan'), findsNothing);

      await tester.tap(find.text('Tandai semua dibaca'));
      await tester.pump();
      expect((notificationCubit.state as NotificationLoaded).unreadCount, 0);

      await notificationCubit.close();
      await settingsCubit.close();
    },
  );

  testWidgets('Riwayat Aktivitas menampilkan banner saat preferensi nonaktif', (
    tester,
  ) async {
    final settingsCubit = SettingsCubit();
    await settingsCubit.loadSettings();
    await settingsCubit.toggleNotifications(false);
    final notificationCubit =
        _TestNotificationCubit()..setState(
          NotificationLoaded([
            NotificationItem(
              id: 'n1',
              type: 'system',
              title: 'Mode Perawatan',
              body: 'Maintenance lokal aktif.',
              timestamp: DateTime.now(),
            ),
          ]),
        );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<SettingsCubit>.value(value: settingsCubit),
          BlocProvider<NotificationCubit>.value(value: notificationCubit),
        ],
        child: MaterialApp(
          theme: AppTheme.light(AppTheme.deepGreen),
          home: const NotificationCenterPage(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));

    expect(
      find.textContaining('Notifikasi aktivitas sedang nonaktif'),
      findsOneWidget,
    );
    expect(find.text('Mode Perawatan'), findsOneWidget);

    await notificationCubit.close();
    await settingsCubit.close();
  });

  testWidgets('Input helper memakai token radius Solarium bersama', (
    tester,
  ) async {
    late InputDecoration decoration;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(AppTheme.deepGreen),
        home: Builder(
          builder: (context) {
            decoration = solariumInputDecoration(
              context,
              labelText: 'Nama',
              hintText: 'Masukkan nama',
              prefixIcon: Icons.person_rounded,
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    final enabledBorder = decoration.enabledBorder as OutlineInputBorder;

    expect(
      enabledBorder.borderRadius,
      BorderRadius.circular(SolariumInputTokens.borderRadius),
    );
    expect(decoration.contentPadding, SolariumInputTokens.contentPadding);
    expect(decoration.fillColor, AppColors.surfaceControl(false));
  });

  testWidgets('Input helper dark mode memakai surface control solid', (
    tester,
  ) async {
    late InputDecoration decoration;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(AppTheme.deepGreen),
        home: Builder(
          builder: (context) {
            decoration = solariumInputDecoration(
              context,
              labelText: 'Nama',
              hintText: 'Masukkan nama',
              prefixIcon: Icons.person_rounded,
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(decoration.fillColor, AppColors.surfaceControl(true));
  });

  testWidgets('Admin overview uses operational insights and export area', (
    tester,
  ) async {
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 844));

    final accessCubit = AccessCubit(SecureStorageService());
    accessCubit.togglePermission('adminCanExportData', false);
    addTearDown(accessCubit.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: accessCubit,
        child: MaterialApp(
          theme: AppTheme.light(AppTheme.deepGreen),
          home: Scaffold(
            body: Builder(
              builder:
                  (context) => CustomScrollView(
                    slivers: buildAdminOverviewSlivers(
                      context: context,
                      state: AdminLoaded(const [], const [], const []),
                      isDark: false,
                      accentColor: AppTheme.deepGreen,
                      isDesktop: false,
                      onMenuSelected: (_) {},
                      onAddUser: () {},
                      onExportPdf: () {},
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Belum Dibina'), findsOneWidget);
    expect(find.text('Antrean Persetujuan'), findsWidgets);
    expect(find.text('Catatan Perlu Dicek'), findsOneWidget);
    expect(find.text('Beban Mentor'), findsOneWidget);
    expect(find.text('Laporan & Ekspor'), findsOneWidget);
    expect(find.text('Ekspor Laporan Admin'), findsOneWidget);
    expect(find.text('Ekspor PDF'), findsNothing);
    expect(find.text('Total Santri'), findsNothing);
    expect(find.text('Admin'), findsNothing);
    expect(find.text('Export PDF'), findsNothing);

    await tester.tap(find.text('Ekspor Laporan Admin'));
    await tester.pump();
    expect(
      find.text('Izin ekspor data admin sedang dinonaktifkan.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 2300));
  });

  testWidgets('Admin directory toolbars use consistent mobile grammar', (
    tester,
  ) async {
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 844));

    final adminCubit = AdminCubit(SantriRepositoryImpl());
    final santriSearchController = TextEditingController();
    final mentorSearchController = TextEditingController();
    addTearDown(adminCubit.close);
    addTearDown(santriSearchController.dispose);
    addTearDown(mentorSearchController.dispose);

    final state = AdminLoaded(
      const [],
      const [],
      const [],
      santriDirectory: const DirectoryViewState<SantriDirectoryItem>(
        totalCount: 35,
      ),
      mentorDirectory: const DirectoryViewState<MentorDirectoryItem>(
        totalCount: 21,
      ),
    );

    await tester.pumpWidget(
      BlocProvider.value(
        value: adminCubit,
        child: MaterialApp(
          theme: AppTheme.light(AppTheme.deepGreen),
          home: Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                RegisteredSantriToolbar(
                  state: state,
                  isDark: false,
                  accentColor: AppTheme.deepGreen,
                  isDesktop: false,
                  searchController: santriSearchController,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 360,
                  child: Builder(
                    builder:
                        (context) => CustomScrollView(
                          slivers: buildAdminDirektoriMentorSlivers(
                            context: context,
                            state: state,
                            isDark: false,
                            accentColor: AppTheme.deepGreen,
                            isDesktop: false,
                            onMenuSelected: (_) {},
                            searchController: mentorSearchController,
                          ),
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Cari nama, ID, mentor, target...'), findsOneWidget);
    expect(find.text('Cari nama, ID mentor...'), findsOneWidget);
    expect(find.text('Filter'), findsOneWidget);
    expect(find.text('Menampilkan 0 dari 35 santri'), findsOneWidget);
    expect(find.text('Menampilkan 0 dari 21 mentor'), findsOneWidget);
    expect(find.text('Urut: A-Z'), findsNWidgets(2));
    expect(find.textContaining('A → Z'), findsNothing);
  });

  testWidgets(
    'Mentor overview shows locked notice when quick actions are off',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(AppTheme.deepGreen),
          home: Scaffold(
            body: CustomScrollView(
              slivers: buildMentorOverviewSlivers(
                santriList: const [],
                isLoading: false,
                isDark: false,
                accentColor: AppTheme.deepGreen,
                access: const AccessState(
                  mentorCanEditSantri: false,
                  mentorCanTransferSantri: false,
                  mentorCanInputSetoran: false,
                ),
                onShowRegistrationRequestDialog: () {},
                onShowAddSantriDialog: () {},
                onOpenDaftarBimbingan: () {},
                onShowQuickInputSetoranSheet: (_) {},
                onOpenSantriDetail: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Aksi Cepat'), findsOneWidget);
      expect(
        find.text('Aksi cepat mentor dikunci oleh admin.'),
        findsOneWidget,
      );
      expect(find.text('Tambah Santri'), findsNothing);
      expect(find.text('Input Setoran'), findsNothing);
    },
  );

  testWidgets('Mentor santri detail uses Solarium shell and permissions', (
    tester,
  ) async {
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 844));

    final repository = SantriRepositoryImpl();
    final accessCubit =
        _TestAccessCubit()
          ..setAccess(const AccessState(mentorCanInputSetoran: true));
    final mentorCubit = MentorCubit(
      repository,
      '888',
      accessCubit: accessCubit,
    );
    final notificationCubit = NotificationCubit();
    addTearDown(mentorCubit.close);
    addTearDown(accessCubit.close);
    addTearDown(notificationCubit.close);

    final santri = SantriModel(
      id: 'S999',
      name: 'Santri Uji',
      progressList: [
        SurahProgress(surahName: 'Al-Mulk', completedAyahs: 12),
        SurahProgress(surahName: 'Al-Baqarah', completedAyahs: 222),
      ],
      history: [
        SetoranLog(
          surahName: 'Al-Mulk',
          startAyat: 1,
          endAyat: 6,
          date: DateTime(2026, 6, 7),
          assessment: const {'tajwid': 88, 'lancar': 84},
          notes: 'Catatan pendek',
        ),
      ],
      sholatRecords: [
        SholatRecord(
          date: DateTime(2026, 6, 10),
          trackingType: SholatRecord.trackingTypeWajib,
          isSubuh: true,
          isDzuhur: false,
          isAshar: true,
          isMaghrib: false,
          isIsya: false,
        ),
      ],
      photoUrl: '',
      mentorId: '888',
      personalia: const {
        'santriId': 'S999',
        'gender': 'L',
        'pob': 'Padang',
        'dob': '04/06/2014',
        'hp': '6281234567890',
        'wali': 'Wali Uji',
        'province': 'Sumatera Barat',
        'regency': 'Kota Padang',
        'district': 'Kuranji',
        'address_detail': 'Gunung Sarik',
        'address': 'Gunung Sarik, Kuranji, Kota Padang, Sumatera Barat',
        'tahunMasuk': '2026',
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(AppTheme.deepGreen),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AccessCubit>.value(value: accessCubit),
            BlocProvider<MentorCubit>.value(value: mentorCubit),
            BlocProvider<NotificationCubit>.value(value: notificationCubit),
          ],
          child: SantriDetailPage(santri: santri),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(SolariumBackground), findsOneWidget);
    expect(find.text('Detail Santri'), findsOneWidget);
    expect(find.text('Detail Riwayat Santri'), findsNothing);
    expect(find.text('Santri Binaan'), findsOneWidget);
    expect(find.text('Biodata'), findsNothing);
    expect(find.byTooltip('Biodata Santri'), findsOneWidget);
    expect(find.text('Al-Mulk'), findsOneWidget);
    expect(find.text('Al-Baqarah'), findsNothing);
    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Selengkapnya...'), findsNothing);
    expect(find.text('Hafalan'), findsOneWidget);
    expect(find.text('Tilawah'), findsOneWidget);
    expect(find.text('Sholat'), findsOneWidget);
    expect(find.text('ID Santri'), findsNothing);
    expect(find.text('Input Setoran'), findsOneWidget);
    expect(find.text('Keahlian'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SolariumCard &&
            widget.glassVariant == SolariumGlassVariant.card,
      ),
      findsWidgets,
    );

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Hafalan Santri Uji'), findsOneWidget);
    expect(find.text('Proses'), findsOneWidget);
    expect(find.text('Cari nama atau nomor surah...'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Biodata Santri'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Biodata Santri'), findsOneWidget);
    expect(find.text('ID Santri'), findsOneWidget);
    expect(find.text('S999'), findsWidgets);
    expect(find.text('Tahun Masuk'), findsOneWidget);
    expect(find.text('2026'), findsOneWidget);
    expect(find.text('Keahlian'), findsNothing);

    await tester.dragFrom(const Offset(195, 720), const Offset(0, -420));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.dragFrom(const Offset(195, 720), const Offset(0, -420));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Wali Uji'), findsOneWidget);
    expect(find.text('Kuranji'), findsOneWidget);
    expect(find.text('Kota Padang'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Input Setoran'), findsOneWidget);

    accessCubit.setAccess(const AccessState(mentorCanInputSetoran: false));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Input Setoran'), findsNothing);
  });

  testWidgets('Mentor detail dialogs use controlled modal glass', (
    tester,
  ) async {
    final santri = SantriModel(
      id: 'S999',
      name: 'Santri Dialog',
      progressList: const [],
      history: const [],
      photoUrl: '',
      mentorId: '888',
      personalia: const {'gender': 'P'},
    );

    Future<void> pumpDialog(Widget dialog) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(AppTheme.deepGreen),
          home: Scaffold(body: Center(child: dialog)),
        ),
      );
      await tester.pump();
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is SolariumCard &&
              widget.glassVariant == SolariumGlassVariant.modal,
        ),
        findsWidgets,
      );
    }

    await pumpDialog(MentorProgressDialog(santri: santri));
    expect(find.text('Rubrik Penilaian Hafalan'), findsOneWidget);

    await pumpDialog(SantriTadarusDialog(santri: santri));
    expect(find.text('Setor Bacaan\nTilawah Hari Ini'), findsOneWidget);

    await pumpDialog(SantriSholatDialog(santri: santri));
    expect(find.text('Catat Sholat Wajib'), findsOneWidget);
    expect(find.text('Subuh'), findsOneWidget);
    expect(find.text('Isya'), findsOneWidget);
    expect(find.text('Lapor Sholat Sunnah'), findsNothing);

    await pumpDialog(
      SantriSholatDialog(
        santri: santri,
        trackingType: SholatRecord.trackingTypeSunnah,
      ),
    );
    expect(find.text('Lapor Sholat Sunnah'), findsOneWidget);
    expect(
      find.textContaining('Kejujuran adalah jalan menuju ketakwaan'),
      findsNothing,
    );
  });

  testWidgets('AllSurahProgressPage prioritizes in-progress hafalan', (
    tester,
  ) async {
    final santri = SantriModel(
      id: 'S998',
      name: 'Santri Hafalan',
      progressList: [
        SurahProgress(surahName: 'Al-Fatihah', completedAyahs: 7),
        SurahProgress(surahName: 'Al-Mulk', completedAyahs: 12),
      ],
      history: const [],
      photoUrl: '',
      mentorId: '888',
      personalia: const {'gender': 'L'},
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(AppTheme.deepGreen),
        home: AllSurahProgressPage(santri: santri),
      ),
    );
    await tester.pump();

    expect(find.text('Hafalan Santri Hafalan'), findsOneWidget);
    expect(find.text('Proses'), findsOneWidget);
    expect(find.text('Tuntas'), findsOneWidget);
    expect(find.text('Belum'), findsOneWidget);
    expect(find.text('Cari nama atau nomor surah...'), findsOneWidget);
    expect(find.text('Al-Mulk'), findsOneWidget);
    expect(find.text('Al-Fatihah'), findsNothing);
  });

  testWidgets('Mentor penerimaan filter sheet uses Solarium modal glass', (
    tester,
  ) async {
    final santri = SantriModel(
      id: 'S999',
      name: 'Santri Filter',
      progressList: const [],
      history: const [],
      photoUrl: '',
      mentorId: '888',
      personalia: const {'gender': 'L'},
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(AppTheme.deepGreen),
        home: Builder(
          builder:
              (context) => Scaffold(
                body: Center(
                  child: FilledButton(
                    onPressed:
                        () => showPenerimaanFilterSheet(
                          context,
                          santriList: [santri],
                          period: 'semua',
                          santriId: null,
                          type: 'semua',
                          accentColor: AppTheme.deepGreen,
                          isDark: false,
                          onApply: (_, __, ___) {},
                        ),
                    child: const Text('Buka Filter'),
                  ),
                ),
              ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Filter'));
    await tester.pumpAndSettle();

    expect(find.text('Filter setoran'), findsOneWidget);
    expect(find.text('Semua santri'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SolariumCard &&
            widget.glassVariant == SolariumGlassVariant.modal,
      ),
      findsWidgets,
    );
    expect(find.byType(DropdownButtonFormField<String?>), findsOneWidget);
  });

  testWidgets('Mentor laporan uses neutral monitoring copy and export state', (
    tester,
  ) async {
    final santri = SantriModel(
      id: 'S901',
      name: 'Santri Laporan',
      progressList: [SurahProgress(surahName: 'Al-Mulk', completedAyahs: 8)],
      history: const [],
      photoUrl: '',
      mentorId: '888',
      personalia: const {'gender': 'L'},
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(AppTheme.deepGreen),
        home: Scaffold(
          body: Builder(
            builder:
                (context) => CustomScrollView(
                  slivers: buildMentorLaporanSlivers(
                    context: context,
                    santriList: [santri],
                    isLoading: false,
                    isDark: false,
                    accentColor: AppTheme.deepGreen,
                    laporanSegment: 'rekap_7_hari',
                    onLaporanSegmentChanged: (_) {},
                    isExporting: true,
                    onExportPdf: () {},
                  ),
                ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Laporan Bimbingan'), findsOneWidget);
    expect(
      find.text('Pantau tindak lanjut dan rekap catatan 7 hari terakhir.'),
      findsOneWidget,
    );
    expect(find.textContaining('Evaluasi'), findsNothing);
    expect(find.text('Tindak Lanjut'), findsOneWidget);
    expect(find.text('Rekap 7 Hari'), findsOneWidget);
    expect(find.text('Minggu ini'), findsNothing);
    expect(find.text('Catatan'), findsNothing);
    expect(find.text('Setoran 7 Hari'), findsOneWidget);
    expect(find.text('Tilawah 7 Hari'), findsOneWidget);
    expect(find.text('Sholat 7 Hari'), findsOneWidget);
    expect(find.text('Tilawah 0%'), findsNothing);
    expect(find.text('Sholat 0%'), findsNothing);
    expect(find.text('Menyiapkan...'), findsOneWidget);
    expect(find.text('Ekspor PDF'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SolariumCard &&
            widget.glassVariant == SolariumGlassVariant.control,
      ),
      findsWidgets,
    );
  });

  testWidgets('Mentor tindak lanjut renders compact action queue', (
    tester,
  ) async {
    final santri = SantriModel(
      id: 'S902',
      name: 'Santri Perlu Dicek',
      progressList: [SurahProgress(surahName: 'Al-Mulk', completedAyahs: 8)],
      history: const [],
      photoUrl: '',
      mentorId: '888',
      personalia: const {'gender': 'L'},
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(AppTheme.deepGreen),
        home: Scaffold(
          body: Builder(
            builder:
                (context) => CustomScrollView(
                  slivers: buildMentorLaporanSlivers(
                    context: context,
                    santriList: [santri],
                    isLoading: false,
                    isDark: false,
                    accentColor: AppTheme.deepGreen,
                    laporanSegment: 'tindak_lanjut',
                    onLaporanSegmentChanged: (_) {},
                    isExporting: false,
                    onExportPdf: () {},
                    onOpenSantriDetail: (_) {},
                  ),
                ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Tindak Lanjut'), findsOneWidget);
    expect(find.text('Belum ada setoran'), findsOneWidget);
    expect(find.text('Buka Detail'), findsOneWidget);
    expect(
      find.textContaining('Prioritaskan pengecekan hafalan'),
      findsOneWidget,
    );
    expect(find.text('Setoran: 0 sesi'), findsOneWidget);
    expect(find.text('Setoran 7 Hari'), findsNothing);
  });

  testWidgets('Mentor add santri dialog uses modal glass and searchable list', (
    tester,
  ) async {
    final repository = SantriRepositoryImpl();
    final accessCubit =
        _TestAccessCubit()
          ..setAccess(const AccessState(mentorCanTransferSantri: true));
    final mentorCubit = MentorCubit(
      repository,
      '888',
      accessCubit: accessCubit,
    );
    final notificationCubit = NotificationCubit();
    addTearDown(mentorCubit.close);
    addTearDown(accessCubit.close);
    addTearDown(notificationCubit.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(AppTheme.deepGreen),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AccessCubit>.value(value: accessCubit),
            BlocProvider<MentorCubit>.value(value: mentorCubit),
            BlocProvider<NotificationCubit>.value(value: notificationCubit),
          ],
          child: const Scaffold(body: MentorAddSantriDialog()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('Tambah ke Bimbingan'), findsOneWidget);
    expect(find.textContaining('belum memiliki pembimbing'), findsOneWidget);
    expect(find.byIcon(Icons.group_add_rounded), findsOneWidget);
    expect(find.byIcon(Icons.search_rounded), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SolariumCard &&
            widget.glassVariant == SolariumGlassVariant.modal,
      ),
      findsWidgets,
    );
  });

  testWidgets('Mentor registration dialog uses approval queue copy', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(AppTheme.deepGreen),
        home: const Scaffold(body: Center(child: MentorNewSantriDialog())),
      ),
    );

    expect(find.text('Ajukan Santri Baru'), findsOneWidget);
    expect(find.textContaining('Lengkapi data inti'), findsOneWidget);
    expect(find.text('Nama Lengkap Santri'), findsOneWidget);
    expect(find.text('Nama lengkap santri'), findsOneWidget);
    expect(find.text('Ahmad Syafiq'), findsNothing);
    expect(find.text('Jenis Kelamin'), findsOneWidget);
    expect(find.text('Target Hafalan Awal'), findsOneWidget);
    expect(find.text('Tempat Lahir'), findsOneWidget);
    expect(find.text('Tanggal Lahir'), findsOneWidget);
    expect(find.text('Nomor HP Aktif'), findsOneWidget);
    expect(find.text('Kabupaten/Kota'), findsOneWidget);
    expect(find.text('Kecamatan'), findsOneWidget);
    expect(find.text('Nagari/Kelurahan & Detail Alamat'), findsOneWidget);
    expect(find.text('Nama Wali Santri'), findsOneWidget);
    expect(find.text('Tahun Masuk'), findsOneWidget);
    expect(find.textContaining('NIK'), findsNothing);
    expect(find.textContaining('terhubung ke bimbingan Anda'), findsNothing);
  });
}

int _alpha(Color color) => (color.toARGB32() >> 24) & 0xff;

class _TestNotificationCubit extends NotificationCubit {
  void setState(NotificationState nextState) {
    emit(nextState);
  }
}

class _TestAccessCubit extends AccessCubit {
  _TestAccessCubit() : super(SecureStorageService());

  void setAccess(AccessState state) => emit(state);
}

class _RecordingNavigatorObserver extends NavigatorObserver {
  Route<dynamic>? lastPushed;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    lastPushed = route;
    super.didPush(route, previousRoute);
  }
}
