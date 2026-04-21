import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const deepGreen = Color(0xFF1B5E20);
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        if (state is AdminLoading) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: Skeletonizer(
              enabled: true,
              child: CustomScrollView(
                slivers: buildRegisteredSantriDirectorySlivers(
                  context: context,
                  state: _skeletonState(isDark, deepGreen),
                  isDark: isDark,
                  accentColor: isDark ? Colors.greenAccent : deepGreen,
                  isDesktop: isDesktop,
                  searchController: _searchController,
                  includeStandaloneHero: true,
                ),
              ),
            ),
          );
        }

        if (state is AdminLoaded) {
          final accentColor = isDark ? Colors.greenAccent : deepGreen;
          return Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: FloatingActionButton(
              onPressed:
                  () => showDialog(
                    context: context,
                    builder: (_) => AddUserFormDialog(
                      initialRole: UserRole.santri,
                    ),
                  ),
              backgroundColor: accentColor,
              shape: const CircleBorder(),
              elevation: 4,
              child: const Icon(Icons.add, color: Colors.white),
            ),
            body: Skeletonizer(
              enabled: false,
              child: NotificationListener<ScrollNotification>(
                onNotification: (scrollInfo) {
                  if (!state.isLoadingMore &&
                      !state.hasReachedMax &&
                      scrollInfo.metrics.pixels >=
                          scrollInfo.metrics.maxScrollExtent - 200) {
                    context.read<AdminCubit>().loadMore();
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

  AdminLoaded _skeletonState(bool isDark, Color deepGreen) {
    return AdminLoaded(
      [],
      List.generate(
        10,
        (i) => SantriModel(
          id: 'S00$i',
          name: 'Loading Name Placeholder',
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
