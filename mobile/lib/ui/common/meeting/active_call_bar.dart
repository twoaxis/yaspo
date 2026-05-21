import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/meeting/meeting_cubit.dart';
import 'package:yaspo_mobile/platform/meeting_foreground_service.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/meetings/meeting_room_screen.dart';

class ActiveCallBar extends StatefulWidget {
  const ActiveCallBar({super.key});

  @override
  State<ActiveCallBar> createState() => _ActiveCallBarState();
}

class _ActiveCallBarState extends State<ActiveCallBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _dot;
  late Animation<double> _dotAnim;

  @override
  void initState() {
    super.initState();
    _dot = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400));
    _dotAnim = Tween<double>(begin: 1.0, end: 0.3).animate(_dot);
  }

  @override
  void dispose() {
    _dot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MeetingCubit, MeetingState>(
      builder: (context, state) {
        if (state.isActive && state.meeting != null) {
          if (!_dot.isAnimating) {
            _dot.repeat(reverse: true);
          }
        } else {
          if (_dot.isAnimating) {
            _dot.stop();
          }
        }

        if (!state.isActive || state.meeting == null) return const SizedBox.shrink();

        return GestureDetector(
          onTap: () => _openRoom(context, state),
          child: Container(
            height: 56,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF8B1A1A), Color(0xFFA72222)],
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // Animated dot
                AnimatedBuilder(
                  animation: _dotAnim,
                  builder: (_, child) => Opacity(
                    opacity: _dotAnim.value,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Meeting name
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Meeting in progress',
                        style: TextStyle(
                            color: Colors.white60,
                            fontSize: 10,
                            fontWeight: FontWeight.w500),
                      ),
                      Text(
                        state.meeting!.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Mute button
                _BarIconBtn(
                  icon: state.micOn ? Icons.mic : Icons.mic_off,
                  onTap: () async {
                    var cubit = context.read<MeetingCubit>();
                    var newMic = !state.micOn;
                    cubit.setMicOn(newMic);
                    await MeetingForegroundServiceBridge.updateMicState(newMic);
                  },
                ),
                const SizedBox(width: 4),
                // Hang up
                GestureDetector(
                  onTap: () {
                    context.read<MeetingCubit>().endCall();
                    MeetingForegroundServiceBridge.stop();
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.call_end, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openRoom(BuildContext context, MeetingState state) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MeetingRoomScreen(
          token: state.token!,
          meeting: state.meeting!,
          isEducator: state.isEducator,
          classId: state.classId,
          onMeetingEnded: (_) {},
        ),
        fullscreenDialog: true,
      ),
    );
  }
}

class _BarIconBtn extends StatelessWidget {
  const _BarIconBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}
