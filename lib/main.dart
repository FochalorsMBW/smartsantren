import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/services/secure_storage_service.dart';
import 'core/services/operational_storage_migration.dart';
import 'core/network/api_client.dart';
import 'core/access/app_access_policy.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/widgets/solarium_theme_reveal.dart';
import 'core/widgets/solarium_splash_screen.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/forced_password_change_page.dart';
import 'core/settings/settings_cubit.dart';
import 'core/settings/system_settings_repository.dart';

import 'features/mentor/presentation/pages/mentor_dashboard_page.dart';
import 'features/santri/presentation/pages/santri_access_archived_page.dart';
import 'features/santri/presentation/pages/santri_dashboard_page.dart';
import 'features/admin/presentation/pages/admin_dashboard_page.dart';
import 'features/admin/presentation/cubit/admin_cubit.dart';
import 'features/admin/data/repositories/admin_repository.dart';
import 'features/mentor/data/repositories/api_santri_repository.dart';
import 'features/mentor/data/repositories/mentor_repository.dart';
import 'features/mentor/domain/repositories/santri_repository.dart';
import 'features/santri/presentation/cubit/santri_cubit.dart';
import 'features/notifications/presentation/cubit/notification_cubit.dart';
import 'features/notifications/data/repositories/activity_repository.dart';
import 'core/access/access_cubit.dart';
import 'core/widgets/maintenance_page.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await OperationalStorageMigration.run();
  final secureStorage = SecureStorageService();
  late final AuthCubit authCubit;
  final apiClient = ApiClient(
    secureStorage: secureStorage,
    onUnauthorized: () {
      authCubit.expireSession();
    },
  );
  final adminRepository = AdminRepository(apiClient);
  final mentorRepository = MentorRepository(apiClient);
  final activityRepository = ActivityRepository(apiClient);
  final systemSettingsRepository = SystemSettingsRepository(apiClient);
  final SantriRepository santriRepository = ApiSantriRepository(
    adminRepository: adminRepository,
    mentorRepository: mentorRepository,
    secureStorage: secureStorage,
  );
  final accessCubit = AccessCubit(
    secureStorage,
    systemSettingsRepository: systemSettingsRepository,
  );
  await accessCubit.init();
  final authRepository = AuthRepositoryImpl(
    secureStorage: secureStorage,
    apiClient: apiClient,
  );
  final themeCubit = ThemeCubit();
  await themeCubit.loadSavedTheme();

  final settingsCubit = SettingsCubit();
  await settingsCubit.loadSettings();

  authCubit = AuthCubit(
    authRepository: authRepository,
    secureStorage: secureStorage,
    santriRepository: santriRepository,
    accessCubit: accessCubit,
  )..checkAuthStatus();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: apiClient),
        RepositoryProvider.value(value: adminRepository),
        RepositoryProvider.value(value: mentorRepository),
        RepositoryProvider.value(value: activityRepository),
        RepositoryProvider.value(value: systemSettingsRepository),
      ],
      child: ListenableProvider<SantriRepository>.value(
        value: santriRepository,
        child: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: authCubit),
            BlocProvider.value(value: themeCubit),
            BlocProvider.value(value: settingsCubit),
            BlocProvider(
              create:
                  (_) =>
                      AdminCubit(santriRepository, accessCubit: accessCubit)
                        ..fetchAdminData(),
            ),
            BlocProvider(
              create:
                  (_) => SantriCubit(
                    repository: santriRepository,
                    authCubit: authCubit,
                  ),
            ),
            BlocProvider(
              create:
                  (_) =>
                      NotificationCubit(activityRepository: activityRepository)
                        ..loadNotifications(),
            ),
            BlocProvider.value(value: accessCubit),
          ],
          child: const SmartSantrenApp(),
        ),
      ),
    ),
  );
}

class SmartSantrenApp extends StatelessWidget {
  const SmartSantrenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) {
        return BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, settingsState) {
            return MaterialApp(
              title: 'SmartSantren',
              themeMode: themeState.mode,
              theme: AppTheme.light(themeState.accentColor),
              darkTheme: AppTheme.dark(themeState.accentColor),
              debugShowCheckedModeBanner: false,
              locale: const Locale('id', 'ID'),
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
              builder: (context, child) {
                // Apply global font scaling based on settings
                final scaleFactor = settingsState.fontSize / 14.0;

                return MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scaleFactor)),
                  child: SolariumThemeReveal(
                    themeMode: themeState.mode,
                    child: child!,
                  ),
                );
              },
              home: BlocBuilder<AuthCubit, AuthState>(
                builder: (context, authState) {
                  if (authState is AuthInitial || authState is AuthLoading) {
                    return const SolariumSplashScreen();
                  } else if (authState is Authenticated) {
                    if (authState.user.personalia['mustChangePassword'] ==
                        'true') {
                      return const ForcedPasswordChangePage();
                    }
                    return BlocBuilder<AccessCubit, AccessState>(
                      builder: (context, accessState) {
                        final role = authState.user.role;
                        final isAdmin = role.name == 'admin';
                        if (accessState.maintenanceMode && !isAdmin) {
                          return const SolariumMaintenancePage();
                        }

                        if (isAdmin) {
                          return const AdminDashboardPage();
                        } else if (role.name == 'mentor') {
                          return const MentorDashboardPage();
                        } else if (AppAccessPolicy.canOpenDirectSantriDashboard(
                          role,
                        )) {
                          return const SantriDashboardPage();
                        }

                        return const SantriAccessArchivedPage();
                      },
                    );
                  }
                  return const LoginPage();
                },
              ),
            );
          },
        );
      },
    );
  }
}
