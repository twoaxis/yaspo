import 'package:flutter/material.dart';
import 'package:yaspo_educators/model/announcement/announcement.dart';
import 'package:yaspo_educators/services/announcement_service.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/app/announcements/screen/add_announcements.dart';
import 'package:yaspo_educators/ui/common/border_container.dart';
import 'package:yaspo_educators/ui/common/custom_padding.dart';
import 'package:yaspo_educators/values/spaces.dart';

class AnnouncementScreen extends StatefulWidget {
  const AnnouncementScreen({super.key});

  @override
  State<AnnouncementScreen> createState() => _AnnouncementScreenState();
}

class _AnnouncementScreenState extends State<AnnouncementScreen> {
  bool loading = false;
  bool error = false;
  List<Announcements> announcements = [];

  @override
  void initState() {
    super.initState();
    fetchAnnouncements();
  }

  Future<void> fetchAnnouncements() async {
    setState(() {
      loading = true;
      error = false;
    });

    AnnouncementServices()
        .getAnnouncements()
        .then((results) {
          setState(() {
            announcements = results!;
            error = false;
          });
        })
        .catchError((_) {
          setState(() => error = true);
        })
        .whenComplete(() => setState(() => loading = false));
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
              IconButton(
                icon: Icon(Icons.add, size: 32, color: colorScheme.onPrimary),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddAnnouncements(),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 28),
          Expanded(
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
                : SingleChildScrollView(
                    child: Column(
                      children: List.generate(announcements.length, (index) {
                        final announcement = announcements[index];
                        return Padding(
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
                                        child: Text(
                                          announcement.authorName,
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                            color: colorScheme.onPrimary,
                                          ),
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        icon: Icon(
                                          Icons.more_vert,
                                          size: 24,
                                          color: colorScheme.onPrimary,
                                        ),
                                        color: Colors.white,
                                        position: PopupMenuPosition.under,
                                        onSelected: (value) {
                                          if (value == 'delete') {
                                            print('Delete clicked');
                                          }
                                        },
                                        itemBuilder: (BuildContext context) => [
                                          const PopupMenuItem(
                                            value: 'delete',
                                            child: Text(
                                              'Delete',
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ),
                                        ],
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
          ),
        ],
      ),
    );
  }
}
