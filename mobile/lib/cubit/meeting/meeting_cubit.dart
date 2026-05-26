import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/model/meeting/meeting.dart';

class MeetingState {
  final bool isActive;
  final String? token;
  final Meeting? meeting;
  final bool isEducator;
  final bool micOn;
  final bool camOn;
  final String classId;

  const MeetingState({
    this.isActive = false,
    this.token,
    this.meeting,
    this.isEducator = false,
    this.micOn = false,
    this.camOn = false,
    this.classId = 'single',
  });

  MeetingState copyWith({
    bool? isActive,
    String? token,
    Meeting? meeting,
    bool? isEducator,
    bool? micOn,
    bool? camOn,
    String? classId,
  }) {
    return MeetingState(
      isActive: isActive ?? this.isActive,
      token: token ?? this.token,
      meeting: meeting ?? this.meeting,
      isEducator: isEducator ?? this.isEducator,
      micOn: micOn ?? this.micOn,
      camOn: camOn ?? this.camOn,
      classId: classId ?? this.classId,
    );
  }
}

class MeetingCubit extends Cubit<MeetingState> {
  MeetingCubit() : super(const MeetingState());

  void startOrJoin({
    required String token,
    required Meeting meeting,
    required bool isEducator,
    required String classId,
  }) {
    emit(MeetingState(
      isActive: true,
      token: token,
      meeting: meeting,
      isEducator: isEducator,
      micOn: false,
      camOn: false,
      classId: classId,
    ));
  }

  void setMicOn(bool value) {
    emit(state.copyWith(micOn: value));
  }

  void setCamOn(bool value) {
    emit(state.copyWith(camOn: value));
  }

  void updateMeeting(Meeting meeting) {
    emit(state.copyWith(meeting: meeting));
  }

  void endCall() {
    emit(const MeetingState());
  }
}
