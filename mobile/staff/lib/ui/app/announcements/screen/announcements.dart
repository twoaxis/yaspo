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
import 'package:yaspo_staff/ui/common/border_container.dart';
import 'package:yaspo_staff/ui/common/custom_padding.dart';
import 'package:yaspo_staff/util/time_format.dart';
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

      if (!mounted) return;
      setState(() {
        announcements = data;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => error = true);
    } finally {
      if (!mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(fullscreenSpacing),
      child: RefreshIndicator(
        onRefresh: fetchAnnouncements,
        color: colorScheme.primary,
        backgroundColor: colorScheme.surface,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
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
                    builder: (BuildContext context, User? user) {
                      if (user!.permissions.contains(Permission.EDUCATOR)) {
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
                                builder: (context) =>
                                    AddAnnouncement(name: authorName),
                              ),
                            );

                            if (newAnnouncement != null) {
                              setState(() {
                                announcements.insert(0, newAnnouncement);
                              });
                            }
                          },
                        );
                      }
                      return SizedBox();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.6,
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : error
                    ? const Center(
                        child: Text(
                          'Failed to load announcements. Please try again.',
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : announcements.isEmpty
                    ? const Center(
                        child: Text(
                          'No announcements available.',
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : Column(
                        children: List.generate(announcements.length, (index) {
                          final announcement = announcements[index];
                          return Padding(
                            key: ValueKey(announcement.id),
                            padding: const EdgeInsets.only(bottom: 21),
                            child: BorderedContainer(
                              child: CustomPadding(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        ClipRRect(
                                          child: Image.asset(
                                            "assets/images/profile_picture.png",
                                            width: 40,
                                            height: 40,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: ListTile(
                                            title: Text(
                                              announcement.authorName,
                                              style: TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.bold,
                                                color: colorScheme.onPrimary,
                                              ),
                                            ),
                                            subtitle: Text(
                                              formatTimeAgo(
                                                createdAt:
                                                    announcement.createdAt,
                                              ),
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w400,
                                                color: colorScheme.onPrimary,
                                              ),
                                            ),
                                          ),
                                        ),
                                        BlocBuilder<UserCubit, User?>(
                                          builder: (BuildContext context, User? user) {
                                            if (user!.permissions.contains(
                                              Permission.EDUCATOR,
                                            )) {
                                              return PopupMenuButton<String>(
                                                icon: Icon(
                                                  Icons.more_vert,
                                                  size: 24,
                                                  color: colorScheme.onPrimary,
                                                ),
                                                color: Colors.white,
                                                position:
                                                    PopupMenuPosition.under,
                                                onSelected: (value) async {
                                                  if (value == 'delete') {
                                                    final confirm = await showDialog<bool>(
                                                      context: context,
                                                      builder: (context) => AlertDialog(
                                                        title: const Text(
                                                          'Delete Announcement',
                                                        ),
                                                        content: const Text(
                                                          'Are you sure you want to delete this announcement?',
                                                        ),
                                                        actions: [
                                                          TextButton(
                                                            onPressed: () =>
                                                                Navigator.pop(
                                                                  context,
                                                                  false,
                                                                ),
                                                            child: const Text(
                                                              'Cancel',
                                                            ),
                                                          ),
                                                          TextButton(
                                                            onPressed: () =>
                                                                Navigator.pop(
                                                                  context,
                                                                  true,
                                                                ),
                                                            child: const Text(
                                                              'Delete',
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    );

                                                    if (confirm == true) {
                                                      try {
                                                        await GetIt.I<
                                                              AnnouncementService
                                                            >()
                                                            .deleteAnnouncement(
                                                              announcementId:
                                                                  announcement
                                                                      .id,
                                                            );

                                                        setState(() {
                                                          announcements
                                                              .removeWhere(
                                                                (a) =>
                                                                    a.id ==
                                                                    announcement
                                                                        .id,
                                                              );
                                                        });

                                                        if (context.mounted) {
                                                          ScaffoldMessenger.of(
                                                            context,
                                                          ).showSnackBar(
                                                            const SnackBar(
                                                              content: Text(
                                                                'Announcement deleted successfully',
                                                              ),
                                                              backgroundColor:
                                                                  Colors.green,
                                                              behavior:
                                                                  SnackBarBehavior
                                                                      .floating,
                                                            ),
                                                          );
                                                        }
                                                      } catch (e) {
                                                        if (context.mounted) {
                                                          ScaffoldMessenger.of(
                                                            context,
                                                          ).showSnackBar(
                                                            SnackBar(
                                                              content: const Text(
                                                                'Sorry: Failed to delete announcement',
                                                              ),
                                                              backgroundColor:
                                                                  colorScheme
                                                                      .primary,
                                                              behavior:
                                                                  SnackBarBehavior
                                                                      .floating,
                                                            ),
                                                          );
                                                        }
                                                      }
                                                    }
                                                  }
                                                },
                                                itemBuilder: (context) => [
                                                  PopupMenuItem(
                                                    value: 'delete',
                                                    child: Text(
                                                      'Delete',
                                                      style: TextStyle(
                                                        color: colorScheme
                                                            .onPrimary,
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            }
                                            return SizedBox();
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      announcement.content,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                        color: colorScheme.onPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
