import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/announcement_service.dart';
import 'package:yaspo_mobile/model/announcement/announcement.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/announcement/announcement_widget.dart';
import 'package:yaspo_mobile/ui/common/skeleton/skeletons.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AnnouncementScreen extends StatefulWidget {
  const AnnouncementScreen({super.key, this.classId = 'single'});
  final String classId;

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
      var data = await GetIt.I<AnnouncementService>().getAnnouncements(
        widget.classId,
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_announcements',
        parameters: {'type': 'student', 'status': 'success'},
      );
      if (mounted) {
        setState(() {
          announcements = data;
        });
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_announcements',
        parameters: {'type': 'student', 'status': 'failed'},
      );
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
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Announcements',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 28),
            Expanded(
              child: RefreshIndicator(
                onRefresh: fetchAnnouncements,
                color: Theme.of(context).colorScheme.primary,
                backgroundColor: Theme.of(context).colorScheme.surface,
                child: _buildContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (loading && announcements.isEmpty) {
      return ListView.separated(
        itemCount: 10,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) => const AnnouncementSkeleton(),
      );
    }

    if (error && announcements.isEmpty) {
      return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Text(
                  "Failed to load announcements.\nPlease try again later.",
                  style: TextStyle(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.5),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        },
      );
    }

    if (announcements.isEmpty) {
      return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Text(
                  "No announcements available.",
                  style: TextStyle(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.5),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        },
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 16),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: announcements.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        var announcement = announcements[index];
        return AnnouncementWidget(announcement: announcement);
      },
    );
  }
}
