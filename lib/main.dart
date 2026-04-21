import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/services/secure_storage_service.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/widgets/solarium_theme_reveal.dart';
import 'core/widgets/solarium_splash_screen.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/profile/presentation/pages/profile_settings_page.dart';
import 'core/settings/settings_cubit.dart';

import 'features/mentor/presentation/pages/mentor_dashboard_page.dart';
import 'features/santri/presentation/pages/santri_dashboard_page.dart';
import 'features/admin/presentation/pages/admin_dashboard_page.dart';
import 'features/admin/presentation/cubit/admin_cubit.dart';
import 'features/mentor/data/repositories/santri_repository_impl.dart';
import 'features/santri/presentation/cubit/santri_cubit.dart';
import 'features/notifications/presentation/cubit/notification_cubit.dart';
import 'core/access/access_cubit.dart';
import 'core/widgets/maintenance_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final secureStorage = SecureStorageService();
  final authRepository = AuthRepositoryImpl(secureStorage: secureStorage);
  final themeCubit = ThemeCubit();
  await themeCubit.loadSavedTheme();

  final settingsCubit = SettingsCubit();
  await settingsCubit.loadSettings();

  final authCubit = AuthCubit(
    authRepository: authRepository,
    secureStorage: secureStorage,
  )..checkAuthStatus();

  final apiClient = ApiClient(
    secureStorage: secureStorage,
    onUnauthorized: () {
      authCubit.logout();
    },
  );

  final accessCubit = AccessCubit(secureStorage);
  await accessCubit.init();

  runApp(
    MultiRepositoryProvider(
      providers: [RepositoryProvider.value(value: apiClient)],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authCubit),
          BlocProvider.value(value: themeCubit),
          BlocProvider.value(value: settingsCubit),
          BlocProvider(
            create: (_) => AdminCubit(SantriRepositoryImpl())..fetchAdminData(),
          ),
          BlocProvider(create: (_) => SantriCubit()..loadSantri()),
          BlocProvider(create: (_) => NotificationCubit()..loadNotifications()),
          BlocProvider.value(value: accessCubit),
        ],
        child: const SmartSantrenApp(),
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
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              debugShowCheckedModeBanner: false,
              builder: (context, child) {
                // Apply global font scaling based on settings
                final scaleFactor = settingsState.fontSize / 14.0;

                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(scaleFactor),
                  ),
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
                    return BlocBuilder<AccessCubit, AccessState>(
                      builder: (context, accessState) {
                        final isAdmin = authState.user.role.name == 'admin';
                        if (accessState.maintenanceMode && !isAdmin) {
                          return const SolariumMaintenancePage();
                        }

                        if (isAdmin) {
                          return const AdminDashboardPage();
                        } else if (authState.user.role.name == 'mentor') {
                          return const MentorDashboardPage();
                        } else {
                          return const SantriDashboardPage();
                        }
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

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({Key? key}) : super(key: key);

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const SantriDashboardPage(),
    const MentorDashboardPage(),
    const AdminDashboardPage(),
    const ProfileSettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true, // Biarkan body tembus ke bawah navigasi
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border(
            top: BorderSide(
              color:
                  isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.grey.withValues(alpha: 0.2),
              width: 0.5,
            ),
          ),
        ),
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
            child: NavigationBar(
              backgroundColor:
                  isDark
                      ? Colors.black.withValues(alpha: 0.6)
                      : Colors.white.withValues(alpha: 0.75), // Transparan agar blur terlihat
              elevation: 0,
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.school_outlined),
                  selectedIcon: Icon(Icons.school),
                  label: 'Santri',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outline),
                  selectedIcon: Icon(Icons.people),
                  label: 'Mentor',
                ),
                NavigationDestination(
                  icon: Icon(Icons.admin_panel_settings_outlined),
                  selectedIcon: Icon(Icons.admin_panel_settings),
                  label: 'Admin',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
