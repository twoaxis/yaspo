import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/announcement_service.dart';
import 'package:yaspo_staff/cubit/user/user_cubit.dart';
import 'package:yaspo_staff/enums/permission.dart';
import 'package:yaspo_staff/model/announcement/announcement.dart';
import 'package:yaspo_staff/model/user/user.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/announcements/screen/add_announcement.dart';
import 'package:yaspo_staff/ui/app/announcements/widget/announcement_body.dart';
import 'package:yaspo_staff/ui/common/border_container.dart';
import 'package:yaspo_staff/ui/common/custom_padding.dart';
import 'package:yaspo_staff/ui/common/message/empty_message.dart';
import 'package:yaspo_staff/ui/common/message/error_message.dart';
import 'package:yaspo_staff/values/spaces.dart';

class AnnouncementScreen extends StatefulWidget {
  const AnnouncementScreen({super.key});

  @override
  State<AnnouncementScreen> createState() => _AnnouncementScreenState();
}

class _AnnouncementScreenState extends State<AnnouncementScreen> {
  bool loading = false;
  bool error = false;
  List<Announcement> announcements = [];

  @override
  void initState() {
    super.initState();
    fetchAnnouncements();
  }

  Future<void> fetchAnnouncements() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = false;
    });

    try {
      var data = await GetIt.I<AnnouncementService>().getAnnouncements();
      if (mounted) {
        setState(() {
          announcements = data;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => error = true);
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(fullscreenSpacing),
      child: Column(
        children: [
          const SizedBox(height: 27),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Announcements',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimary,
                ),
              ),
              BlocBuilder<UserCubit, User?>(
                builder: (context, user) {
                  if (user?.permissions.contains(Permission.EDUCATOR) ??
                      false) {
                    return IconButton(
                      icon: Icon(
                        Icons.add,
                        size: 32,
                        color: colorScheme.onPrimary,
                      ),
                      onPressed: () async {
                        final authorName = announcements.isNotEmpty
                            ? announcements.first.authorName
                            : "You";
                        final newAnnouncement = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddAnnouncement(name: authorName),
                          ),
                        );
                        if (newAnnouncement != null && mounted) {
                          setState(
                            () => announcements.insert(0, newAnnouncement),
                          );
                        }
                      },
                    );
                  }
                  return const SizedBox();
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: RefreshIndicator(
              onRefresh: fetchAnnouncements,
              color: colorScheme.primary,
              backgroundColor: colorScheme.surface,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    loading
                        ? SizedBox(
                            height: MediaQuery.of(context).size.height * 0.6,
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          )
                        : error
                        ? SizedBox(
                            height: MediaQuery.of(context).size.height * 0.6,
                            child: const Center(
                              child: ErrorMessage(
                                text:
                                    'Failed to load announcements. Please try again.',
                              ),
                            ),
                          )
                        : announcements.isEmpty
                        ? SizedBox(
                            height: MediaQuery.of(context).size.height * 0.6,
                            child: const Center(
                              child: EmptyMessage(
                                text: 'No announcements available.',
                              ),
                            ),
                          )
                        : Column(
                            children: List.generate(announcements.length, (
                              index,
                            ) {
                              final announcement = announcements[index];
                              return Padding(
                                key: ValueKey(announcement.id),
                                padding: EdgeInsets.only(
                                  bottom: 21,
                                  top: index == 0 ? 8 : 0,
                                ),
                                child: BorderedContainer(
                                  child: CustomPadding(
                                    child: AnnouncementBody(
                                      announcement: announcement,
                                      onDelete: () {
                                        setState(() {
                                          announcements.removeWhere(
                                            (a) => a.id == announcement.id,
                                          );
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
