import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:juju/features/welcome/data/repos/welcome_repo.dart';
import 'package:juju/core/di/injection.dart';
import 'package:juju/features/party/data/models/participant.dart';

part 'party_state.dart';
part 'party_cubit.freezed.dart';

class PartyCubit extends Cubit<PartyState> {
  final FirebaseAuth _firebaseAuth = getIt<FirebaseAuth>();
  final WelcomeRepository _welcomeRepo = getIt<WelcomeRepository>();

  PartyCubit() : super(const PartyState.initial());

  Future<void> initParty(String code) async {
    emit(const PartyState.loading());
    try {
      String name = 'You';
      final user = _firebaseAuth.currentUser;
      if (user != null && user.displayName != null && user.displayName!.isNotEmpty) {
        name = user.displayName!;
      } else {
        name = await _welcomeRepo.getGuestName() ?? 'You';
      }

      final participants = [
        Participant(name: name, isHost: true, emoji: '👑'),
        Participant(name: 'Alex', isHost: false, emoji: '🎸'),
        Participant(name: 'Sam', isHost: false, emoji: '🎤'),
        Participant(name: 'Jordan', isHost: false, emoji: '🎧'),
      ];

      emit(PartyState.success(
        partyCode: code,
        participants: participants,
        isPlaying: false,
        queue: [],
      ));
    } catch (e) {
      emit(PartyState.error(message: e.toString()));
    }
  }

  void addTrack(MusicTrack track) {
    state.whenOrNull(success: (code, participants, currentTrack, queue, isPlaying) {
      if (currentTrack == null) {
        emit((state as _Success).copyWith(currentTrack: track, isPlaying: true));
      } else {
        emit((state as _Success).copyWith(queue: [...queue, track]));
      }
    });
  }

  void togglePlay() {
    state.whenOrNull(success: (code, participants, currentTrack, queue, isPlaying) {
      emit((state as _Success).copyWith(isPlaying: !isPlaying));
    });
  }

  void nextTrack() {
    state.whenOrNull(success: (code, participants, currentTrack, queue, isPlaying) {
      if (queue.isNotEmpty) {
        final next = queue.first;
        final newQueue = queue.sublist(1);
        emit((state as _Success).copyWith(currentTrack: next, queue: newQueue));
      }
    });
  }
}
