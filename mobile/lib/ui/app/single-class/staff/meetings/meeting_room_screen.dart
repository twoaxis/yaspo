import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:yaspo_mobile/abstract/meeting_service.dart';
import 'package:yaspo_mobile/cubit/meeting/meeting_cubit.dart';
import 'package:yaspo_mobile/model/meeting/meeting.dart';
import 'package:yaspo_mobile/model/meeting/meeting_chat_message.dart';
import 'package:yaspo_mobile/platform/meeting_foreground_service.dart';

const _livekitUrl = 'wss://livekit.staging.yaspo.twoaxis.org';

class MeetingRoomScreen extends StatefulWidget {
  const MeetingRoomScreen({
    super.key,
    required this.token,
    required this.meeting,
    required this.isEducator,
    required this.classId,
    required this.onMeetingEnded,
  });
  final String token;
  final Meeting meeting;
  final bool isEducator;
  final String classId;
  final void Function(Meeting) onMeetingEnded;

  @override
  State<MeetingRoomScreen> createState() => _MeetingRoomScreenState();
}

class _MeetingRoomScreenState extends State<MeetingRoomScreen> {
  Room? _room;
  bool _connected = false;
  String? _connectionError;

  bool _micOn = false;
  bool _camOn = false;

  VideoTrack? _localVideoTrack;
  final Map<String, VideoTrack> _remoteVideoTracks = {};
  final Map<String, AudioTrack> _remoteAudioTracks = {};
  final Map<String, bool> _remoteMicMuted = {};
  List<RemoteParticipant> _remoteParticipants = [];

  List<MeetingChatMessage> _chatMessages = [];
  final _chatController = TextEditingController();
  final _chatScrollController = ScrollController();
  bool _sendingChat = false;

  int _activeTab = 0; // 0=video, 1=participants, 2=chat
  StreamSubscription? _serviceEventSub;

  final _meetingService = GetIt.I<MeetingService>();

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _connect();
    _listenServiceEvents();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    _chatController.dispose();
    _chatScrollController.dispose();
    _serviceEventSub?.cancel();
    _room?.disconnect();
    MeetingForegroundServiceBridge.stop();
    super.dispose();
  }

  void _listenServiceEvents() {
    _serviceEventSub = MeetingForegroundServiceBridge.events.listen((event) {
      if (!mounted) return;
      if (event == 'mute') _toggleMic();
      if (event == 'hangup') _handleLeave();
    });
  }

  Future<void> _connect() async {
    var room = Room(
      roomOptions: const RoomOptions(adaptiveStream: true, dynacast: true),
    );
    _room = room;

    var listener = room.createListener();
    listener
      ..on<ParticipantConnectedEvent>((_) => _refreshParticipants())
      ..on<ParticipantDisconnectedEvent>((_) => _refreshParticipants())
      ..on<TrackSubscribedEvent>((e) => _onTrackSubscribed(e))
      ..on<TrackUnsubscribedEvent>((e) => _onTrackUnsubscribed(e))
      ..on<TrackMutedEvent>((e) => _onTrackMuted(e, true))
      ..on<TrackUnmutedEvent>((e) => _onTrackMuted(e, false))
      ..on<LocalTrackPublishedEvent>((e) => _onLocalTrackPublished(e))
      ..on<LocalTrackUnpublishedEvent>((e) => _onLocalTrackUnpublished(e))
      ..on<DataReceivedEvent>((e) => _onDataReceived(e))
      ..on<RoomDisconnectedEvent>((_) => _handleLeave());

    try {
      await room.connect(_livekitUrl, widget.token);
      if (!mounted) return;
      setState(() => _connected = true);
      _refreshParticipants();
      _loadChatHistory();
      MeetingForegroundServiceBridge.start(
          meetingName: widget.meeting.name, micOn: false);
      context.read<MeetingCubit>().setMicOn(false);
      context.read<MeetingCubit>().setCamOn(false);
    } catch (e) {
      if (mounted) setState(() => _connectionError = 'Failed to connect. Please try again.');
    }
  }

  void _refreshParticipants() {
    if (!mounted || _room == null) return;
    setState(() {
      _remoteParticipants = _room!.remoteParticipants.values.toList();
    });
  }

  void _onTrackSubscribed(TrackSubscribedEvent e) {
    if (!mounted) return;
    var identity = e.participant.identity;
    setState(() {
      if (e.track is VideoTrack) {
        _remoteVideoTracks[identity] = e.track as VideoTrack;
      } else if (e.track is AudioTrack) {
        _remoteAudioTracks[identity] = e.track as AudioTrack;
      }
    });
  }

  void _onTrackUnsubscribed(TrackUnsubscribedEvent e) {
    if (!mounted) return;
    var identity = e.participant.identity;
    setState(() {
      if (e.track is VideoTrack) _remoteVideoTracks.remove(identity);
      if (e.track is AudioTrack) _remoteAudioTracks.remove(identity);
    });
  }

  void _onTrackMuted(dynamic e, bool muted) {
    if (!mounted) return;
    var pub = e.publication as TrackPublication?;
    var participant = e.participant as Participant?;
    if (pub?.kind == TrackType.AUDIO && participant != null) {
      setState(() => _remoteMicMuted[participant.identity] = muted);
    }
  }

  void _onLocalTrackPublished(LocalTrackPublishedEvent e) {
    if (!mounted) return;
    if (e.publication.kind == TrackType.VIDEO) {
      setState(() => _localVideoTrack = e.publication.track as VideoTrack?);
    }
  }

  void _onLocalTrackUnpublished(LocalTrackUnpublishedEvent e) {
    if (!mounted) return;
    if (e.publication.kind == TrackType.VIDEO) {
      setState(() => _localVideoTrack = null);
    }
  }

  void _onDataReceived(DataReceivedEvent e) {
    if (!mounted) return;
    try {
      var json = jsonDecode(utf8.decode(e.data)) as Map<String, dynamic>;
      if (json['type'] == 'chat') {
        var msg = MeetingChatMessage.fromJson(json);
        setState(() => _chatMessages.add(msg));
        _scrollChatToBottom();
      }
    } catch (err, stack) {
      debugPrint('Error parsing received data: $err\n$stack');
    }
  }

  Future<void> _loadChatHistory() async {
    try {
      var msgs = await _meetingService.getChatMessages(widget.meeting.id, widget.classId);
      if (mounted) {
        setState(() => _chatMessages = msgs);
        _scrollChatToBottom();
      }
    } catch (err, stack) {
      debugPrint('Error loading chat history: $err\n$stack');
    }
  }

  void _scrollChatToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _toggleMic() async {
    if (_room?.localParticipant == null) return;
    var enabled = !_micOn;
    try {
      await _room!.localParticipant!.setMicrophoneEnabled(enabled);
      if (!mounted) return;
      setState(() => _micOn = enabled);
      context.read<MeetingCubit>().setMicOn(enabled);
      await MeetingForegroundServiceBridge.updateMicState(enabled);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to access microphone. Please check permissions.')),
        );
      }
    }
  }

  Future<void> _toggleCam() async {
    if (_room?.localParticipant == null) return;
    var enabled = !_camOn;
    try {
      await _room!.localParticipant!.setCameraEnabled(enabled);
      if (!mounted) return;
      setState(() => _camOn = enabled);
      context.read<MeetingCubit>().setCamOn(enabled);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to access camera. Please check permissions.')),
        );
      }
    }
  }

  bool _isLeaving = false;

  Future<void> _handleLeave() async {
    if (_isLeaving) return;
    _isLeaving = true;
    await _room?.disconnect();
    MeetingForegroundServiceBridge.stop();
    if (!mounted) return;
    context.read<MeetingCubit>().endCall();
    try {
      await _meetingService.leaveMeeting(widget.meeting.id, widget.classId);
    } catch (_) {}
    if (mounted) Navigator.pop(context);
  }

  Future<void> _handleEnd() async {
    if (_isLeaving) return;
    _isLeaving = true;
    await _room?.disconnect();
    MeetingForegroundServiceBridge.stop();
    if (!mounted) return;
    context.read<MeetingCubit>().endCall();
    try {
      await _meetingService.endMeeting(widget.meeting.id, widget.classId);
    } catch (_) {}
    widget.onMeetingEnded(widget.meeting.copyWith(status: 'COMPLETED'));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _sendChat() async {
    var text = _chatController.text.trim();
    if (text.isEmpty || _sendingChat || _room == null || _room!.localParticipant == null) return;
    _chatController.clear();
    setState(() => _sendingChat = true);
    try {
      var msg = await _meetingService.sendChatMessage(widget.meeting.id, text, widget.classId);
      var data = utf8.encode(jsonEncode({
        'type': 'chat',
        'id': msg.id,
        'meetingId': msg.meetingId,
        'senderId': msg.senderId,
        'senderName': msg.senderName,
        'message': msg.message,
        'sentAt': msg.sentAt,
      }));
      await _room!.localParticipant!.publishData(data, reliable: true);
      if (mounted) {
        setState(() => _chatMessages.add(msg));
        _scrollChatToBottom();
      }
    } catch (err, stack) {
      debugPrint('Error sending chat message: $err\n$stack');
    } finally {
      if (mounted) setState(() => _sendingChat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    var primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            if (!_connected && _connectionError == null) _buildConnecting(),
            if (_connectionError != null) _buildError(),
            if (_connected)
              Expanded(
                child: Column(
                  children: [
                    // Tab bar
                    _buildTabBar(primary),
                    // Content
                    Expanded(child: _buildTabContent()),
                    // Controls
                    _buildControls(context),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    var count = _remoteParticipants.length + 1;
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFA72222),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.meeting.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFA72222)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(Icons.people_outline, size: 16, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
          const SizedBox(width: 4),
          Text('$count', style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
        ],
      ),
    );
  }

  Widget _buildConnecting() => Expanded(
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text('Connecting to room…', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
        ],
      ),
    ),
  );

  Widget _buildError() => Expanded(
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.videocam_off_outlined, size: 60, color: Color(0xFFA72222)),
            const SizedBox(height: 16),
            const Text('Connection Failed', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(_connectionError ?? '', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFA72222), foregroundColor: Colors.white),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildTabBar(Color primary) {
    var tabs = [('Video', Icons.videocam_outlined), ('People', Icons.people_outline), ('Chat', Icons.chat_bubble_outline)];
    return Container(
      height: 44,
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: Row(
        children: List.generate(tabs.length, (i) {
          var active = _activeTab == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _activeTab = i),
              child: Container(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: active ? primary : Colors.transparent, width: 2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(tabs[i].$2, size: 14, color: active ? primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)),
                    const SizedBox(width: 4),
                    Text(tabs[i].$1, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: active ? primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4))),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTabContent() {
    return switch (_activeTab) {
      0 => _buildVideoGrid(),
      1 => _buildParticipantsList(),
      2 => _buildChat(),
      _ => const SizedBox(),
    };
  }

  Widget _buildVideoGrid() {
    var tiles = <Widget>[
      _VideoTile(
        label: '${_room?.localParticipant?.name ?? 'You'} (You)',
        videoTrack: _camOn ? _localVideoTrack : null,
        isMuted: !_micOn,
        isLocal: true,
      ),
      ..._remoteParticipants.map((p) => _VideoTile(
        label: p.name.isNotEmpty ? p.name : p.identity,
        videoTrack: _remoteVideoTracks[p.identity],
        isMuted: _remoteMicMuted[p.identity] ?? false,
      )),
    ];

    // Render remote audio tracks
    var audioWidgets = _remoteAudioTracks.values.map((t) => _AudioTrackWidget(track: t)).toList();

    return Stack(
      children: [
        GridView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: tiles.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: tiles.length == 1 ? 1 : 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 9 / 16,
          ),
          itemBuilder: (_, i) => tiles[i],
        ),
        ...audioWidgets,
      ],
    );
  }

  Widget _buildParticipantsList() {
    var all = [
      {'name': _room?.localParticipant?.name ?? 'You', 'isMe': true, 'isMuted': !_micOn},
      ..._remoteParticipants.map((p) => {'name': p.name.isNotEmpty ? p.name : p.identity, 'isMe': false, 'isMuted': _remoteMicMuted[p.identity] ?? false}),
    ];
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: all.length,
      separatorBuilder: (_, index) => const Divider(height: 1),
      itemBuilder: (_, i) {
        var p = all[i];
        var muted = p['isMuted'] as bool;
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
          ),
          title: Text('${p['name']}${p['isMe'] == true ? ' (You)' : ''}',
              style: const TextStyle(fontWeight: FontWeight.w500)),
          trailing: Icon(
            muted ? Icons.mic_off : Icons.mic,
            color: muted ? Colors.red : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
            size: 18,
          ),
        );
      },
    );
  }

  Widget _buildChat() {
    var myId = _room?.localParticipant?.identity ?? '';
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _chatScrollController,
            padding: const EdgeInsets.all(12),
            itemCount: _chatMessages.length,
            itemBuilder: (_, i) {
              var msg = _chatMessages[i];
              var isMe = msg.senderId == myId;
              return Align(
                alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isMe ? const Color(0xFFA72222) : Theme.of(context).colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text(isMe ? 'You' : msg.senderName,
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                              color: isMe ? Colors.white70 : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                      const SizedBox(height: 2),
                      Text(msg.message,
                          style: TextStyle(fontSize: 14, color: isMe ? Colors.white : Theme.of(context).colorScheme.onSurface)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
            border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatController,
                  decoration: InputDecoration(
                    hintText: 'Type a message…',
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: (_) => _sendChat(),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _sendChat,
                child: Container(
                  width: 40, height: 40,
                  decoration: const BoxDecoration(color: Color(0xFFA72222), shape: BoxShape.circle),
                  child: const Icon(Icons.send, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControls(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ControlButton(
            icon: _micOn ? Icons.mic : Icons.mic_off,
            label: _micOn ? 'Mute' : 'Unmute',
            active: _micOn,
            onTap: _toggleMic,
          ),
          _ControlButton(
            icon: _camOn ? Icons.videocam : Icons.videocam_off,
            label: _camOn ? 'Stop Cam' : 'Start Cam',
            active: _camOn,
            onTap: _toggleCam,
          ),
          _LeaveButton(label: 'Leave', onTap: _handleLeave),
          if (widget.isEducator)
            _EndButton(onTap: _handleEnd),
        ],
      ),
    );
  }
}

// ─── Video Tile ─────────────────────────────────────────────────────────────

class _VideoTile extends StatelessWidget {
  const _VideoTile({required this.label, this.videoTrack, this.isMuted = false, this.isLocal = false});
  final String label;
  final VideoTrack? videoTrack;
  final bool isMuted;
  final bool isLocal;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          border: Border.all(
            color: isLocal ? const Color(0xFFA72222) : Theme.of(context).colorScheme.outlineVariant,
            width: isLocal ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (videoTrack != null)
              VideoTrackRenderer(videoTrack!)
            else
              Center(
                child: Icon(Icons.person, size: 48,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2)),
              ),
            Positioned(
              bottom: 8, left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
            ),
            if (isMuted)
              Positioned(
                top: 8, right: 8,
                child: Container(
                  width: 24, height: 24,
                  decoration: const BoxDecoration(color: Color(0xFFDC2626), shape: BoxShape.circle),
                  child: const Icon(Icons.mic_off, color: Colors.white, size: 13),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Audio Widget ────────────────────────────────────────────────────────────

class _AudioTrackWidget extends StatefulWidget {
  const _AudioTrackWidget({required this.track});
  final AudioTrack track;
  @override
  State<_AudioTrackWidget> createState() => _AudioTrackWidgetState();
}

class _AudioTrackWidgetState extends State<_AudioTrackWidget> {
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

// ─── Control Buttons ─────────────────────────────────────────────────────────

class _ControlButton extends StatelessWidget {
  const _ControlButton({required this.icon, required this.label, required this.onTap, this.active = true});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? Theme.of(context).colorScheme.surface : const Color(0xFFF5E5E5),
              border: Border.all(color: active ? Theme.of(context).colorScheme.outlineVariant : Colors.transparent),
            ),
            child: Icon(icon, color: active ? Theme.of(context).colorScheme.onSurface : const Color(0xFFDC2626), size: 22),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
      ],
    );
  }
}

class _LeaveButton extends StatelessWidget {
  const _LeaveButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 52, height: 52,
            decoration: const BoxDecoration(color: Color(0xFFDC2626), shape: BoxShape.circle),
            child: const Icon(Icons.call_end, color: Colors.white, size: 22),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6))),
      ],
    );
  }
}

class _EndButton extends StatelessWidget {
  const _EndButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFB91C1C),
          borderRadius: BorderRadius.circular(26),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.call_end, color: Colors.white, size: 18),
            SizedBox(width: 6),
            Text('End All', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
