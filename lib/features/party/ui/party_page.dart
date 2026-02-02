import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:juju/core/theming/app_theme.dart';
import 'package:juju/core/di/injection.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:juju/features/welcome/data/repos/welcome_repo.dart';
import 'package:juju/features/music/ui/widgets/music_search_sheet.dart';
import 'package:juju/features/music/ui/widgets/music_player_bar.dart';
import 'package:google_fonts/google_fonts.dart';

class PartyPage extends StatefulWidget {
  final String partyCode;

  const PartyPage({super.key, required this.partyCode});

  @override
  State<PartyPage> createState() => _PartyPageState();
}

class _PartyPageState extends State<PartyPage> with TickerProviderStateMixin {
  late AnimationController _circleController;
  late AnimationController _glassController;
  final List<Participant> _participants = [];
  MusicTrack? _currentTrack;
  final List<MusicTrack> _queue = [];
  bool _isPlaying = false;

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
    
    _loadParticipants();
  }

  Future<void> _loadParticipants() async {
    String name = 'You';
    final user = getIt<FirebaseAuth>().currentUser;
    if (user != null && user.displayName != null && user.displayName!.isNotEmpty) {
      name = user.displayName!;
    } else {
      final welcomeRepo = getIt<WelcomeRepository>();
      name = await welcomeRepo.getGuestName() ?? 'You';
    }
    
    setState(() {
      _participants.add(Participant(name: name, isHost: true, emoji: '👑'));
      _participants.add(Participant(name: 'Alex', isHost: false, emoji: '🎸'));
      _participants.add(Participant(name: 'Sam', isHost: false, emoji: '🎤'));
      _participants.add(Participant(name: 'Jordan', isHost: false, emoji: '🎧'));
    });
  }

  @override
  void dispose() {
    _circleController.dispose();
    _glassController.dispose();
    super.dispose();
  }

  void _copyCode() {
    Clipboard.setData(ClipboardData(text: widget.partyCode));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Party code copied!')),
    );
  }

  void _showMusicSearch() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MusicSearchSheet(
        onTrackSelected: (track) {
          setState(() {
            if (_currentTrack == null) {
              _currentTrack = track;
              _isPlaying = true;
            } else {
              _queue.add(track);
            }
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050510),
      body: Stack(
        children: [
          // Unified Mesh Background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.5, -0.3),
                  radius: 1.5,
                  colors: [
                    Color(0xFF1E1E4F),
                    Color(0xFF050510),
                  ],
                ),
              ),
            ),
          ),
          
          // Floating Orbs
          AnimatedBuilder(
            animation: _glassController,
            builder: (context, child) {
              return Stack(
                children: [
                  Positioned(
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
                  ),
                ],
              );
            },
          ),

          SafeArea(
            child: Column(
              children: [
                // Minimal Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _copyCode,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.partyCode,
                                style: GoogleFonts.outfit(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 2,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(Icons.copy_rounded, size: 16, color: Colors.white.withValues(alpha: 0.4)),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.share_rounded, color: Colors.white, size: 18),
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ),

                // Party Dynamic Circle
                Expanded(
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _circleController,
                      builder: (context, child) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            // Glowing Pulse Ring
                            Container(
                              width: 300,
                              height: 300,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                                  width: 2,
                                ),
                              ),
                            ),
                            // Gradient Core
                            Container(
                              width: 240,
                              height: 240,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: SweepGradient(
                                  colors: [
                                    AppTheme.primaryColor.withValues(alpha: 0.8),
                                    AppTheme.secondaryColor.withValues(alpha: 0.8),
                                    AppTheme.accentColor.withValues(alpha: 0.8),
                                    AppTheme.primaryColor.withValues(alpha: 0.8),
                                  ],
                                  transform: GradientRotation(_circleController.value * 2 * math.pi),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryColor.withValues(alpha: 0.2),
                                    blurRadius: 50,
                                    spreadRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                            // Inner Glass Plate
                            Container(
                              width: 220,
                              height: 220,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF0A0A1F),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 30,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(32.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (_currentTrack != null) ...[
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
                                          _currentTrack!.title,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _currentTrack!.artist,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.white.withValues(alpha: 0.5),
                                          ),
                                        ),
                                      ] else ...[
                                        const Text('🎧', style: TextStyle(fontSize: 40)),
                                        const SizedBox(height: 12),
                                        Text(
                                          'Waiting for music...',
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.3),
                                            fontSize: 14,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Avatars
                            ..._buildParticipantAvatars(),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                // Queue Section (Casual & Clean)
                if (_queue.isNotEmpty)
                  Container(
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
                        ...(_queue.take(2).map((track) => Padding(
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
                        ))),
                      ],
                    ),
                  ),

                const SizedBox(height: 24),

                // Unified Add Music Button
                Padding(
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
                      onPressed: _showMusicSearch,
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
                ),

                const SizedBox(height: 12),

                // Player Bar Integration
                if (_currentTrack != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: MusicPlayerBar(
                      track: _currentTrack!,
                      isPlaying: _isPlaying,
                      onPlayPause: () => setState(() => _isPlaying = !_isPlaying),
                      onNext: () {
                        if (_queue.isNotEmpty) {
                          setState(() {
                            _currentTrack = _queue.removeAt(0);
                          });
                        }
                      },
                    ),
                  ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildParticipantAvatars() {
    final widgets = <Widget>[];
    final radius = 170.0;
    
    for (var i = 0; i < _participants.length; i++) {
        // Reduced number of angles for cleaner look
      final angle = (i / _participants.length) * 2 * math.pi - math.pi / 2;
      final x = radius * math.cos(angle);
      final y = radius * math.sin(angle);
      
      widgets.add(
        Transform.translate(
          offset: Offset(x, y),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF16163F),
                  border: Border.all(
                    color: _participants[i].isHost 
                        ? AppTheme.primaryColor 
                        : Colors.white.withValues(alpha: 0.1),
                    width: 2,
                  ),
                  boxShadow: [
                    if (_participants[i].isHost)
                      BoxShadow(
                        color: AppTheme.primaryColor.withValues(alpha: 0.3),
                        blurRadius: 10,
                      ),
                  ],
                ),
                child: Center(
                  child: Text(
                    _participants[i].emoji,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _participants[i].name,
                  style: GoogleFonts.comfortaa(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    return widgets;
  }
}

class Participant {
  final String name;
  final bool isHost;
  final String emoji;

  Participant({
    required this.name,
    required this.isHost,
    required this.emoji,
  });
}
