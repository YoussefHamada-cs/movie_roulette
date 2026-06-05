// lib/screens/match_screen.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../blocs/game_bloc/game_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import 'lobby_screen.dart';
import 'swipe_screen.dart';

class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key});
  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen>
    with TickerProviderStateMixin {
  late final AnimationController _posterAnim;
  late final Animation<double> _posterScale;
  late final Animation<double> _posterRotate;

  @override
  void initState() {
    super.initState();

    _posterAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _posterScale = Tween<double>(
      begin: 0.6,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _posterAnim, curve: Curves.elasticOut));
    _posterRotate = Tween<double>(
      begin: -0.1,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _posterAnim, curve: Curves.easeOut));
    _posterAnim.forward();
  }

  @override
  void dispose() {
    _posterAnim.dispose();
    super.dispose();
  }

  Future<void> _searchMovie(String title) async {
    final query = Uri.encodeComponent('$title watch');
    final url = Uri.parse('https://www.google.com/search?q=$query');
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GameBloc, GameState>(
      listener: (context, state) {
        if (state.status == GameStatus.swiping) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const SwipeScreen()),
          );
        }
      },
      builder: (context, state) {
        final movie = state.matchedMovie;

        return Scaffold(
          body: Stack(
            alignment: Alignment.topCenter,
            children: [
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),

                      // Match badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(
                            color: AppColors.goldDim.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Text(
                          '✦  IT\'S A MATCH  ✦',
                          style: GoogleFonts.bebasNeue(
                            fontSize: 14,
                            letterSpacing: 4,
                            color: AppColors.gold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        'It\'s a Match!',
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Everyone liked this movie',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Movie Poster
                      if (movie != null)
                        AnimatedBuilder(
                          animation: _posterAnim,
                          builder: (_, child) => Transform.scale(
                            scale: _posterScale.value,
                            child: Transform.rotate(
                              angle: _posterRotate.value,
                              child: child,
                            ),
                          ),
                          child: Container(
                            width: 200,
                            height: 300,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: CachedNetworkImage(
                                imageUrl: movie.posterUrl,
                                fit: BoxFit.cover,
                                placeholder: (_, __) =>
                                    Container(color: AppColors.surface2),
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 20),

                      if (movie != null) ...[
                        Text(
                          movie.title,
                          style: Theme.of(context).textTheme.displaySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              movie.year,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            const Text(
                              '  •  ',
                              style: TextStyle(color: AppColors.textDim),
                            ),
                            const Text('⭐', style: TextStyle(fontSize: 14)),
                            const SizedBox(width: 4),
                            Text(
                              movie.ratingFormatted,
                              style: const TextStyle(
                                color: AppColors.gold,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            if (movie.genres.isNotEmpty) ...[
                              const Text(
                                '  •  ',
                                style: TextStyle(color: AppColors.textDim),
                              ),
                              Text(
                                movie.genres.first,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],

                      const SizedBox(height: 20),

                      // Agreed by
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Agreed by',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textDim,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: (state.gameRoom?.members ?? [])
                                  .map(
                                    (m) => Container(
                                      width: 38,
                                      height: 38,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.green.withValues(
                                          alpha: 0.15,
                                        ),
                                        border: Border.all(
                                          color: AppColors.green,
                                          width: 2,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        m.emoji,
                                        style: const TextStyle(fontSize: 18),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // CTA buttons
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: movie != null
                              ? () => _searchMovie(movie.title)
                              : null,
                          icon: const Icon(Icons.play_arrow_rounded, size: 22),
                          label: const Text('Search for movie & start'),
                        ),
                      ),

                      const SizedBox(height: 10),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () =>
                              context.read<GameBloc>().add(PlayAgain()),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textSecondary,
                            side: const BorderSide(color: AppColors.surface3),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text('🔄 Search for another movie'),
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextButton(
                        onPressed: () {
                          context.read<GameBloc>().add(LeaveRoom());
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LobbyScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        child: const Text(
                          'Exit to main menu',
                          style: TextStyle(color: AppColors.textDim),
                        ),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
