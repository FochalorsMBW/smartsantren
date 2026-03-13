import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/notification_cubit.dart';
import '../cubit/notification_state.dart';

class NotificationPanel extends StatelessWidget {
  const NotificationPanel({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final deepGreen = const Color(0xFF1B5E20);

    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        final items =
            state is NotificationLoaded ? state.items : <NotificationItem>[];

        return Container(
          width: 350,
          height: 400,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow:
                isDark
                    ? []
                    : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
            border: Border.all(
              color: isDark ? Colors.white12 : Colors.grey.shade200,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Notifikasi',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.greenAccent : deepGreen,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        context.read<NotificationCubit>().markAllRead();
                      },
                      child: const Text(
                        'Tandai sudah dibaca',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child:
                    items.isEmpty
                        ? const Center(
                          child: Text(
                            'Belum ada notifikasi',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                        : ListView.separated(
                          itemCount: items.length,
                          separatorBuilder:
                              (context, index) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            final isUnread = !item.isRead;
                            final hoursAgo =
                                DateTime.now()
                                    .difference(item.timestamp)
                                    .inHours;

                            return InkWell(
                              onTap: () {
                                context.read<NotificationCubit>().markRead(
                                  item.id,
                                );
                              },
                              child: Container(
                                color:
                                    isUnread
                                        ? (isDark
                                            ? deepGreen.withOpacity(0.2)
                                            : Colors.green.shade50)
                                        : Colors.transparent,
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        isDark
                                            ? Colors.grey.shade800
                                            : Colors.grey.shade200,
                                    child: Icon(
                                      index % 2 == 0
                                          ? Icons.check_circle_outline
                                          : Icons.assignment_late_outlined,
                                      color:
                                          index % 2 == 0
                                              ? Colors.green
                                              : Colors.orange,
                                      size: 20,
                                    ),
                                  ),
                                  title: Text(
                                    item.title,
                                    style: TextStyle(
                                      fontWeight:
                                          isUnread
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                      fontSize: 14,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text(
                                      item.body,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color:
                                            isDark
                                                ? Colors.grey.shade400
                                                : Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                                  trailing: Text(
                                    '$hoursAgo jam lalu',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color:
                                          isDark
                                              ? Colors.grey.shade500
                                              : Colors.grey.shade400,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
              ),
              const Divider(height: 1),
              InkWell(
                onTap: () {},
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Lihat Semua Notifikasi',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isDark ? Colors.greenAccent : deepGreen,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
