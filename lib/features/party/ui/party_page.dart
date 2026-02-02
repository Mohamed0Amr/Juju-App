import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:juju/core/theming/app_theme.dart';
import 'package:juju/core/di/injection.dart';
import 'package:juju/features/party/logic/party_cubit.dart';
import 'package:juju/features/music/ui/widgets/music_search_sheet.dart';
import 'package:juju/features/music/ui/widgets/music_player_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:juju/features/party/ui/widgets/party_header.dart';
import 'package:juju/features/party/ui/widgets/party_circle.dart';
import 'package:juju/features/party/ui/widgets/participant_avatar.dart';
import 'package:juju/features/party/data/models/participant.dart';

class PartyPage extends StatefulWidget {
  final String partyCode;

  const PartyPage({super.key, required this.partyCode});

  @override
  State<PartyPage> createState() => _PartyPageState();
}

class _PartyPageState extends State<PartyPage> with TickerProviderStateMixin {
  late AnimationController _circleController;
  late AnimationController _glassController;

  @override
  void initState() {
    super.initState();
    _circleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
    
    _glassController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _circleController.dispose();
    _glassController.dispose();
    super.dispose();
  }

  void _showMusicSearch(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MusicSearchSheet(
        onTrackSelected: (track) => context.read<PartyCubit>().addTrack(track),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<PartyCubit>()..initParty(widget.partyCode),
      child: BlocBuilder<PartyCubit, PartyState>(
        builder: (context, state) {
          return state.when(
            initial: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
            loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
            error: (message) => Scaffold(body: Center(child: Text(message))),
            success: (code, participants, currentTrack, queue, isPlaying) => Scaffold(
              backgroundColor: const Color(0xFF050510),
              body: Stack(
                children: [
                  _buildBackground(),
                  _buildFloatingOrbs(),
                  SafeArea(
                    child: Column(
                      children: [
                        PartyHeader(
                          partyCode: code,
                          onBack: () => Navigator.pop(context),
                          onCopy: () => _copyCode(code),
                          onShare: () {},
                        ),
                        Expanded(
                          child: Center(
                            child: PartyCircle(
                              circleController: _circleController,
                              centerChild: _buildMusicStatus(currentTrack),
                              participantWidgets: _buildParticipantWidgets(participants),
                            ),
                          ),
                        ),
                        if (queue.isNotEmpty) _buildQueue(queue),
                        const SizedBox(height: 24),
                        _buildAddMusicButton(context),
                        const SizedBox(height: 12),
                        if (currentTrack != null)
                          _buildPlayerBar(context, currentTrack, isPlaying),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Party code copied!')),
    );
  }

  Widget _buildBackground() {
    return Positioned.fill(
      child: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.5, -0.3),
            radius: 1.5,
            colors: [Color(0xFF1E1E4F), Color(0xFF050510)],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingOrbs() {
    return AnimatedBuilder(
      animation: _glassController,
      builder: (context, child) {
        return Positioned(
          top: 150 + (_glassController.value * 30),
          left: -50,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  blurRadius: 100,
                  spreadRadius: 20,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMusicStatus(MusicTrack? track) {
    if (track == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🎧', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 12),
          Text(
            'Waiting for music...',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'STREAMING',
          style: GoogleFonts.outfit(
            color: AppTheme.primaryColor,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          track.title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          track.artist,
          style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.5)),
        ),
      ],
    );
  }

  List<Widget> _buildParticipantWidgets(List<Participant> participants) {
    final widgets = <Widget>[];
    const radius = 170.0;
    for (var i = 0; i < participants.length; i++) {
      final angle = (i / participants.length) * 2 * math.pi - math.pi / 2;
      widgets.add(
        ParticipantAvatar(
          name: participants[i].name,
          emoji: participants[i].emoji,
          isHost: participants[i].isHost,
          radius: radius,
          angle: angle,
        ),
      );
    }
    return widgets;
  }

  Widget _buildQueue(List<MusicTrack> queue) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'UP NEXT',
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: Colors.white.withValues(alpha: 0.3),
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          ...(queue.take(2).map((track) => _buildQueueItem(track))),
        ],
      ),
    );
  }

  Widget _buildQueueItem(MusicTrack track) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.music_note_rounded, size: 16, color: AppTheme.primaryColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.title,
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  track.artist,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddMusicButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: () => _showMusicSearch(context),
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: const Text(
            'Add Music',
            style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 16),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerBar(BuildContext context, MusicTrack track, bool isPlaying) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: MusicPlayerBar(
        track: track,
        isPlaying: isPlaying,
        onPlayPause: () => context.read<PartyCubit>().togglePlay(),
        onNext: () => context.read<PartyCubit>().nextTrack(),
      ),
    );
  }
}
