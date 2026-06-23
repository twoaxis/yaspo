import 'dart:async';
import 'package:permission_handler/permission_handler.dart' as ph;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/meeting_service.dart';
import 'package:yaspo_mobile/cubit/meeting/meeting_cubit.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/meeting/meeting.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/meetings/meeting_room_screen.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class MeetingsScreen extends StatefulWidget {
  const MeetingsScreen({
    super.key,
    this.classId = 'single',
  });
  final String classId;

  @override
  State<MeetingsScreen> createState() => _MeetingsScreenState();
}

class _MeetingsScreenState extends State<MeetingsScreen> {
  List<Meeting> _meetings = [];
  bool _loading = true;
  bool _error = false;
  bool _creating = false;
  final _meetingService = GetIt.I<MeetingService>();

  @override
  void initState() {
    super.initState();
    _fetchMeetings();
  }

  Future<void> _fetchMeetings() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      var data = await _meetingService.getMeetings(widget.classId);
      if (mounted) setState(() => _meetings = data);
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool> _requestPermissions() async {
    var results = await [
      ph.Permission.camera,
      ph.Permission.microphone,
      ph.Permission.notification,
    ].request();

    var cameraGranted = results[ph.Permission.camera] == ph.PermissionStatus.granted;
    var micGranted = results[ph.Permission.microphone] == ph.PermissionStatus.granted;

    return cameraGranted && micGranted;
  }

  Future<void> _startMeeting(bool isEducator) async {
    var hasPerms = await _requestPermissions();
    if (!hasPerms) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera and microphone permissions are required.')),
        );
      }
      return;
    }

    var controller = TextEditingController();
    if (!mounted) return;
    var name = await showDialog<String>(
      context: context,
      builder: (ctx) => _CreateMeetingDialog(controller: controller),
    );
    if (name == null || name.trim().isEmpty) return;

    setState(() => _creating = true);
    try {
      var data = await _meetingService.startMeeting(name.trim(), widget.classId);
      var meeting = data['meeting'] as Meeting;
      var token = data['token'] as String;
      if (!mounted) return;
      setState(() {
        _meetings = [meeting, ..._meetings];
      });
      _enterRoom(token: token, meeting: meeting, isEducator: isEducator);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to start meeting.')),
        );
      }
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Future<void> _joinMeeting(Meeting meeting, bool isEducator) async {
    var hasPerms = await _requestPermissions();
    if (!hasPerms) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Camera and microphone permissions are required.')),
        );
      }
      return;
    }

    try {
      var token = await _meetingService.joinMeeting(meeting.id, widget.classId);
      if (!mounted) return;
      _enterRoom(token: token, meeting: meeting, isEducator: isEducator);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This meeting is no longer active.')),
        );
        _fetchMeetings();
      }
    }
  }

  Future<void> _enterRoom({
    required String token,
    required Meeting meeting,
    required bool isEducator,
  }) async {
    context.read<MeetingCubit>().startOrJoin(
      token: token,
      meeting: meeting,
      isEducator: isEducator,
      classId: widget.classId,
    );
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MeetingRoomScreen(
          token: token,
          meeting: meeting,
          isEducator: isEducator,
          classId: widget.classId,
          onMeetingEnded: (updatedMeeting) {
            setState(() {
              _meetings = _meetings.map((m) =>
                m.id == updatedMeeting.id ? updatedMeeting : m
              ).toList();
            });
          },
        ),
        fullscreenDialog: true,
      ),
    );
    _fetchMeetings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: BlocBuilder<UserCubit, User?>(
          builder: (context, user) {
            var isEducator = user?.permissions.contains(Permission.EDUCATOR) ?? false;
            return Column(
              children: [
                _buildHeader(context, isEducator),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _fetchMeetings,
                    color: Theme.of(context).colorScheme.primary,
                    child: _buildBody(context, isEducator),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isEducator) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.onSurface),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Meetings',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                Text(
                  'Join a live session or view past meetings',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: Theme.of(context).colorScheme.onSurface),
            onPressed: _fetchMeetings,
          ),
          if (isEducator)
            _creating
                 ? const SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
                  )
                : IconButton(
                    icon: Icon(Icons.add, color: Theme.of(context).colorScheme.primary, size: 28),
                    onPressed: () => _startMeeting(isEducator),
                  ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, bool isEducator) {
    if (_loading && _meetings.isEmpty) {
      return _buildSkeleton();
    }

    if (_error && _meetings.isEmpty) {
      return LayoutBuilder(builder: (ctx, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.videocam_off_outlined, size: 56,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text('Could not load meetings.',
                      style: TextStyle(
                          fontSize: 16,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                ],
              ),
            ),
          ),
        );
      });
    }

    var active = _meetings.where((m) => m.isActive).toList();
    var past = _meetings.where((m) => !m.isActive).toList();

    if (_meetings.isEmpty) {
      return LayoutBuilder(builder: (ctx, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.video_call_outlined, size: 56,
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text(
                    isEducator ? 'No meetings yet.\nTap + to start one!' : 'No meetings yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
                  ),
                ],
              ),
            ),
          ),
        );
      });
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing, vertical: 12),
      children: [
        if (active.isNotEmpty) ...[
          _sectionLabel('Live Now'),
          const SizedBox(height: 8),
          ...active.map((m) => _ActiveMeetingBanner(
            meeting: m,
            onJoin: () => _joinMeeting(m, isEducator),
          )),
          const SizedBox(height: 24),
        ],
        if (past.isNotEmpty) ...[
          _sectionLabel('Past Meetings'),
          const SizedBox(height: 8),
          ...past.map((m) => _PastMeetingCard(meeting: m)),
        ],
      ],
    );
  }

  Widget _sectionLabel(String text) => Text(
    text.toUpperCase(),
    style: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.8,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45),
    ),
  );

  Widget _buildSkeleton() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing, vertical: 12),
      children: List.generate(4, (i) => _SkeletonCard()),
    );
  }
}

// ─── Active Meeting Banner ──────────────────────────────────────────────────

class _ActiveMeetingBanner extends StatefulWidget {
  const _ActiveMeetingBanner({required this.meeting, required this.onJoin});
  final Meeting meeting;
  final VoidCallback onJoin;

  @override
  State<_ActiveMeetingBanner> createState() => _ActiveMeetingBannerState();
}

class _ActiveMeetingBannerState extends State<_ActiveMeetingBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _dot;
  late Animation<double> _dotAnim;

  @override
  void initState() {
    super.initState();
    _dot = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _dotAnim = Tween<double>(begin: 1.0, end: 0.4).animate(_dot);
  }

  @override
  void dispose() {
    _dot.dispose();
    super.dispose();
  }

  String _formatTime(String dateStr) {
    var d = DateTime.tryParse(dateStr);
    if (d == null) return '';
    return '${d.month}/${d.day} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F0),
        border: Border.all(color: const Color(0xFFFFD0A0)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _dotAnim,
            builder: (_, child) => Opacity(
              opacity: _dotAnim.value,
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Color(0xFFE05F00),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.meeting.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Color(0xFFC84B00),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Started ${_formatTime(widget.meeting.time)}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFFA06030)),
                ),
              ],
            ),
          ),
          BlocBuilder<MeetingCubit, MeetingState>(
            builder: (context, state) {
              var isJoined = state.isActive && state.meeting?.id == widget.meeting.id;
              return ElevatedButton.icon(
                onPressed: isJoined ? null : widget.onJoin,
                icon: const Icon(Icons.videocam, size: 16),
                label: Text(isJoined ? 'Joined' : 'Join'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA72222),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade400,
                  disabledForegroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─── Past Meeting Card ──────────────────────────────────────────────────────

class _PastMeetingCard extends StatelessWidget {
  const _PastMeetingCard({required this.meeting});
  final Meeting meeting;

  String _formatTime(String dateStr) {
    var d = DateTime.tryParse(dateStr);
    if (d == null) return '';
    return '${d.month}/${d.day} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.check_circle_outline,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meeting.name,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatTime(meeting.time),
                  style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Ended',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Skeleton Card ──────────────────────────────────────────────────────────

class _SkeletonCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      height: 70,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

// ─── Create Meeting Dialog ──────────────────────────────────────────────────

class _CreateMeetingDialog extends StatelessWidget {
  const _CreateMeetingDialog({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Start a New Meeting'),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'e.g. Chapter 5 Revision',
          labelText: 'Meeting Name',
        ),
        onSubmitted: (_) => Navigator.pop(context, controller.text),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, controller.text),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFA72222),
            foregroundColor: Colors.white,
          ),
          child: const Text('Start'),
        ),
      ],
    );
  }
}
