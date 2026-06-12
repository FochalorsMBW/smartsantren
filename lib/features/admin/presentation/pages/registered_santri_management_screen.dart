import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/solarium_skeleton.dart';
import '../../../auth/data/models/user_model.dart';
import '../cubit/admin_cubit.dart';
import '../../../mentor/data/models/santri_model.dart';
import '../widgets/add_user_form.dart';
import 'package:smartsantren/features/admin/presentation/registered_santri_directory_slivers.dart';

/// Standalone full-screen route: satu [CustomScrollView] (tanpa nested scaffold admin).
class RegisteredSantriManagementScreen extends StatefulWidget {
  const RegisteredSantriManagementScreen({super.key, this.controller});

  final ScrollController? controller;

  @override
  State<RegisteredSantriManagementScreen> createState() =>
      _RegisteredSantriManagementScreenState();
}

class _RegisteredSantriManagementScreenState
    extends State<RegisteredSantriManagementScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        if (state is AdminLoading) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: SolariumSkeleton(
              enabled: true,
              child: CustomScrollView(
                slivers: buildRegisteredSantriDirectorySlivers(
                  context: context,
                  state: _skeletonState(isDark, accentColor),
                  isDark: isDark,
                  accentColor: accentColor,
                  isDesktop: isDesktop,
                  searchController: _searchController,
                  includeStandaloneHero: true,
                ),
              ),
            ),
          );
        }

        if (state is AdminLoaded) {
          _ensureDirectoryLoaded(context, state);

          return Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: FloatingActionButton(
              onPressed:
                  () => showDialog(
                    context: context,
                    builder:
                        (_) => AddUserFormDialog(initialRole: UserRole.santri),
                  ),
              backgroundColor: accentColor,
              shape: const CircleBorder(),
              elevation: 4,
              child: const Icon(Icons.add, color: Colors.white),
            ),
            body: SolariumSkeleton(
              enabled: false,
              child: NotificationListener<ScrollNotification>(
                onNotification: (scrollInfo) {
                  if (scrollInfo.metrics.extentAfter < 480) {
                    context.read<AdminCubit>().loadMoreSantriDirectory();
                    return true;
                  }
                  return false;
                },
                child: CustomScrollView(
                  controller: widget.controller,
                  slivers: buildRegisteredSantriDirectorySlivers(
                    context: context,
                    state: state,
                    isDark: isDark,
                    accentColor: accentColor,
                    isDesktop: isDesktop,
                    searchController: _searchController,
                    includeStandaloneHero: true,
                  ),
                ),
              ),
            ),
          );
        }

        return const Center(child: Text('Gagal memuat data'));
      },
    );
  }

  int _directoryLimit(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 900) return 80;
    if (width >= 600) return 60;
    return 40;
  }

  void _ensureDirectoryLoaded(BuildContext context, AdminLoaded state) {
    final limit = _directoryLimit(context);
    if (!state.santriDirectory.shouldLoadInitial(limit)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      context.read<AdminCubit>().refreshSantriDirectory(limit: limit);
    });
  }

  AdminLoaded _skeletonState(bool isDark, Color accentColor) {
    return AdminLoaded(
      [],
      List.generate(
        10,
        (i) => SantriModel(
          id: 'S00$i',
          name: 'Memuat data santri',
          photoUrl: '',
          progressList: [],
          history: [],
        ),
      ),
      [],
      isSearching: false,
    );
  }
}
