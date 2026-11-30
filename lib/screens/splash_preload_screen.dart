import 'package:flutter/material.dart';

import '../services/library_service.dart';
import '../theme/app_theme.dart';

class SplashPreloadScreen extends StatelessWidget {
  final LibraryService library;

  const SplashPreloadScreen({super.key, required this.library});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnimatedBuilder(
        animation: library,
        builder: (context, _) {
          return Scaffold(
            body: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF1A233A),
                    AppTheme.bgMidnight,
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [AppTheme.amberPrimary, AppTheme.amberLight],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.amberPrimary.withValues(alpha: 0.35),
                            blurRadius: 36,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.graphic_eq_rounded,
                        size: 52,
                        color: AppTheme.bgMidnight,
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'وتر وسكينة',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'مكتبتك الصوتية الشاملة • قرآن • تواشيح • أناشيد • طرب',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 44),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: LinearProgressIndicator(
                        value: library.preloadProgress,
                        minHeight: 8,
                        backgroundColor: Colors.white12,
                        color: AppTheme.amberPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      library.preloadStatus,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.amberLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
