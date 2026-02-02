part of 'party_cubit.dart';

@freezed
class PartyState with _$PartyState {
  const factory PartyState.initial() = _Initial;
  const factory PartyState.loading() = _Loading;
  const factory PartyState.success({
    required String partyCode,
    required List<Participant> participants,
    MusicTrack? currentTrack,
    required List<MusicTrack> queue,
    required bool isPlaying,
  }) = _Success;
  const factory PartyState.error({required String message}) = _Error;
}
