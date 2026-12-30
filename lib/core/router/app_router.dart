import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../constants/feature_flags.dart';
import '../providers/providers.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/auth/consent_update_screen.dart';

import '../../features/auth/terms_screen.dart';
import '../../features/auth/privacy_policy_screen.dart';
import '../../features/auth/help_support_screen.dart';
import '../../features/auth/cookies_storage_screen.dart';
import '../../features/settings/keyboard_shortcuts_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/home/home_shell_screen.dart';
import '../../features/home/home_content/home_tab.dart';
import '../../features/home/home_content/study_hub_screen.dart';
import '../../features/home/home_content/you_hub_screen.dart';
import '../../features/home/home_content/profile_tab.dart';
import '../../features/home/home_content/progress_tab.dart';
import '../../features/topic_browser/topic_browser_screen.dart';
import '../../features/topic_browser/topic_detail_screen.dart';
import '../../features/quiz/enhanced_quiz_screen.dart';
import '../../features/quiz/answer_review_screen.dart';
import '../../features/test_series/test_series_screen.dart';
import '../../features/test_series/test_result_screen.dart';
import '../../features/test_series/question_paper_selector.dart';
import '../../features/test_series/pdf_picker_screen.dart';
import '../../features/exam_engine/cbt_test_screen.dart';
import '../../features/exam_engine/cbt_result_screen.dart';
import '../../features/exam_engine/cbt_instructions_screen.dart';
import '../../features/exam_engine/adaptive_test_screen.dart';
import '../../core/services/exam_engine_service.dart';
import '../../core/services/dpp_engine.dart';
import '../../core/services/exam_checkpoint_service.dart';
import '../../core/services/onboarding_completion_service.dart';
import '../../core/services/test_analytics_service.dart';
import '../../core/models/question_model.dart';
import '../../core/models/user_progress_model.dart';
import '../../features/study_plan/study_plan_screen.dart';
import '../../features/error_book/error_book_screen.dart';
import '../../features/mark_booster/mark_booster_screen.dart';
import '../../features/flashcards/flashcard_study_screen.dart';
import '../../features/flashcards/flashcard_generate_screen.dart';
import '../../features/flashcards/flashcard_generation_request.dart';
import '../../features/flashcards/flashcard_dashboard_screen.dart';
import '../../features/chatbot/chatbot_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/settings/import_questions_screen.dart';
import '../../features/pdf/downloaded_books_screen.dart';
import '../../features/pdf/ncert_pdf_screen.dart';
import '../../features/pdf/user_pdf_viewer_screen.dart';
import '../../features/resources/resources_screen.dart';
import '../../features/resources/chapter_notes_screen.dart';
import '../../features/bookmarks/bookmarks_dashboard.dart';
import '../../features/study_modules/allen_study_module_screen.dart';
import '../../features/dpp/dpp_screen.dart';
import '../../features/dpp/dpp_attempt_screen.dart';
import '../../features/dpp/dpp_neet_screen.dart';
import '../../features/pyq/pyq_download_screen.dart';
import '../../features/chapter/chapter_landing_screen.dart';
import '../../features/chapter/lesson_screen.dart';
import '../../features/chapter/chapter_quiz_screen.dart';

const _publicRoutes = {'/auth', '/terms', '/privacy', '/help'};

/// Redirect target for `/pyq`.
///
/// Returns `null` (stay) only when [FeatureFlags.pyqDownloads] is on. The fake
/// screen used to animate a progress bar without downloading anything, so while
/// the flag is off a deep link is bounced to the practice hub instead.
///
/// Extracted from the route table so a test can assert the screen is not
/// reachable while the feature is disabled.
String? pyqRouteRedirect() => FeatureFlags.pyqDownloads ? null : '/practice';

final routerProvider = Provider<GoRouter>((ref) {
  // Do NOT ref.watch(authProvider) here: that recreates the GoRouter (resetting
  // the navigation stack and leaking the old router) on every auth change.
  // refreshListenable re-runs the redirect instead, keeping one router alive.
  final refresh = ValueNotifier<int>(0);
  ref.listen(authProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    refreshListenable: refresh,
    initialLocation: '/',
    redirect: (context, state) async {
      final authState = ref.read(authProvider);
      final path = state.matchedLocation;
      final isAuthenticated = authState.status == AuthStatus.authenticated;
      final isLoading = authState.status == AuthStatus.loading;

      if (_publicRoutes.contains(path)) {
        if (path == '/auth' && isAuthenticated) return '/';
        return null;
      }

      if (isLoading) return path == '/loading' ? null : '/loading';
      if (!isAuthenticated) return '/auth';

      final user = authState.user;
      final hasSavedStudySetup =
          user != null &&
          user.batch != null &&
          user.targetYear != null &&
          user.dailyCommitmentMinutes != null;
      final onboardingComplete =
          hasSavedStudySetup ||
          await OnboardingCompletionService.isComplete(
            userId: user?.id,
            isGuest: authState.isGuest,
          );

      if (path == '/loading') {
        return onboardingComplete ? '/' : '/onboarding';
      }
      if (path == '/onboarding') return onboardingComplete ? '/' : null;
      if (!onboardingComplete) return '/onboarding';
      // A consent-version bump gates study until the updated documents are
      // accepted — what the privacy policy promises and what makes the
      // versioned consent rows meaningful. Public routes above already
      // returned, and /onboarding is handled before this, so this only traps
      // authenticated, onboarded users on the re-consent screen.
      if (authState.needsReconsent && path != '/consent-update') {
        return '/consent-update';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/loading',
        builder: (_, _) => Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/images/mitos-app-icon-1024.png',
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'NEET Mitos',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ),
          ),
        ),
      ),

      GoRoute(path: '/auth', builder: (_, _) => const AuthScreen()),
      GoRoute(
        path: '/consent-update',
        builder: (_, _) => const ConsentUpdateScreen(),
      ),
      GoRoute(path: '/terms', builder: (_, _) => const TermsScreen()),
      GoRoute(path: '/privacy', builder: (_, _) => const PrivacyPolicyScreen()),
      // Public, like /terms and /privacy: a signed-out user may need to read
      // how to get help before they can sign in.
      GoRoute(path: '/help', builder: (_, _) => const HelpSupportScreen()),
      // Settings links here ("Cookies & Browser Storage", "Keyboard
      // shortcuts"); both screens existed but had no routes, so the taps
      // hit go_router's error page.
      GoRoute(
        path: '/cookies',
        builder: (_, _) => const CookiesStorageScreen(),
      ),
      GoRoute(
        path: '/shortcuts',
        builder: (_, _) => const KeyboardShortcutsScreen(),
      ),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),

      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => HomeShellScreen(navigationShell: shell),
        branches: [
          // Keep these four branches in the same order as the phone tabs and rail.
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, _) => const HomeTab())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/study',
                builder: (_, state) => StudyHubScreen(
                  initialSection: state.uri.queryParameters['section'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tests',
                builder: (_, _) => const TestSeriesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/you', builder: (_, _) => const YouHubScreen()),
            ],
          ),
        ],
      ),
      GoRoute(path: '/learn', redirect: (_, _) => '/study?section=learn'),
      GoRoute(path: '/practice', redirect: (_, _) => '/study?section=practice'),
      GoRoute(path: '/review', redirect: (_, _) => '/study?section=review'),
      GoRoute(path: '/progress', builder: (_, _) => const ProgressTab()),
      // Secondary study tools remain deep-linkable outside the primary shell.
      GoRoute(
        path: '/flashcards',
        builder: (_, _) => const FlashcardDashboardScreen(),
      ),
      // Detailed profile is reachable from the You destination.
      GoRoute(path: '/profile', builder: (_, _) => const ProfileTab()),

      GoRoute(
        path: '/subjects/:subjectId',
        builder: (_, state) {
          final subjectId = state.pathParameters['subjectId']!;
          final subjectName =
              state.uri.queryParameters['subjectName'] ?? subjectId;
          return TopicBrowserScreen(
            subjectId: subjectId,
            subjectName: subjectName,
          );
        },
      ),
      GoRoute(
        path: '/topic/:topicId',
        builder: (_, state) {
          final topicId = state.pathParameters['topicId']!;
          final subjectName = state.uri.queryParameters['subjectName'] ?? '';
          final chapterName = state.uri.queryParameters['chapterName'] ?? '';
          return TopicDetailScreen(
            topicId: topicId,
            subjectName: subjectName,
            chapterName: chapterName,
          );
        },
      ),
      GoRoute(
        path: '/quiz',
        builder: (_, state) {
          // The Error Book retest passes its questions via extra; topic
          // flows keep using query parameters. Previously extra was
          // silently dropped, so retests opened an empty quiz.
          final extra = state.extra as Map<String, dynamic>?;
          final rawQuestions = extra?['questions'];
          final extraQuestions = rawQuestions is List
              ? rawQuestions.whereType<Question>().toList()
              : null;
          final topicId =
              (extra?['topicId'] as String?) ??
              state.uri.queryParameters['topicId'] ??
              '';
          final topicName =
              (extra?['topicName'] as String?) ??
              state.uri.queryParameters['topicName'] ??
              '';
          final subject =
              (extra?['subject'] as String?) ??
              state.uri.queryParameters['subject'] ??
              '';
          final testType =
              (extra?['testType'] as String?) ??
              state.uri.queryParameters['testType'];
          return EnhancedQuizScreen(
            questions: extraQuestions,
            topicId: topicId,
            topicName: topicName,
            subject: subject,
            testType: testType,
            marksPerCorrect: 4,
            marksPerWrong: -1,
          );
        },
      ),
      GoRoute(
        path: '/adaptive-test',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final initialPool = (extra?['initialPool'] as List<Question>?) ?? [];
          final subject = (extra?['subject'] as String?) ?? 'Biology';
          return AdaptiveTestScreen(initialPool: initialPool, subject: subject);
        },
      ),
      GoRoute(
        path: '/quiz/result',
        redirect: (context, state) {
          final args = state.extra as Map<String, dynamic>?;
          if (args == null || args['attempt'] is! QuizAttempt) return '/';
          return null;
        },
        builder: (_, state) {
          final args = state.extra as Map<String, dynamic>;
          final rawQuestions = args['questions'];
          final questions = rawQuestions is List
              ? rawQuestions.whereType<Question>().toList()
              : <Question>[];
          final answerResults = <int, bool>{};
          final rawResults = args['answerResults'];
          if (rawResults is Map) {
            for (final entry in rawResults.entries) {
              if (entry.key is int && entry.value is bool) {
                answerResults[entry.key as int] = entry.value as bool;
              }
            }
          }
          return TestResultScreen(
            attempt: args['attempt'] as QuizAttempt,
            questions: questions,
            answerResults: answerResults,
          );
        },
      ),
      GoRoute(
        path: '/quiz/review',
        redirect: (context, state) {
          final args = state.extra as Map<String, dynamic>?;
          final rawQuestions = args?['questions'];
          if (args == null ||
              args['attempt'] is! QuizAttempt ||
              rawQuestions is! List ||
              rawQuestions.whereType<Question>().isEmpty) {
            return '/';
          }
          return null;
        },
        builder: (_, state) {
          final args = state.extra as Map<String, dynamic>;
          final rawQuestions = args['questions'] as List;
          final rawResults = args['answerResults'];
          final answerResults = <int, bool>{};
          if (rawResults is Map) {
            for (final entry in rawResults.entries) {
              if (entry.key is int && entry.value is bool) {
                answerResults[entry.key as int] = entry.value as bool;
              }
            }
          }
          return AnswerReviewScreen(
            attempt: args['attempt'] as QuizAttempt,
            questions: rawQuestions.whereType<Question>().toList(),
            answerResults: answerResults,
          );
        },
      ),
      GoRoute(
        path: '/test-series',
        builder: (_, _) => const TestSeriesScreen(),
      ),
      GoRoute(
        path: '/test-series/paper',
        builder: (_, _) => const QuestionPaperSelector(),
      ),
      GoRoute(path: '/pdf-picker', builder: (_, _) => const PdfPickerScreen()),
      GoRoute(path: '/resources', builder: (_, _) => const ResourcesScreen()),
      GoRoute(
        path: '/resources/notes',
        builder: (_, state) => ChapterNotesScreen(
          chapterId: state.uri.queryParameters['chapterId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/pdf/downloaded',
        builder: (_, _) => const DownloadedBooksScreen(),
      ),
      GoRoute(
        path: '/pdf',
        builder: (_, state) {
          final entryId = state.uri.queryParameters['entryId'] ?? '';
          final initialPage = int.tryParse(
            state.uri.queryParameters['initialPage'] ?? '',
          );
          return NcertPdfScreen(entryId: entryId, initialPage: initialPage);
        },
      ),
      GoRoute(
        path: '/user-pdf',
        builder: (_, state) {
          final pdfId = state.uri.queryParameters['pdfId'] ?? '';
          final initialPage = int.tryParse(
            state.uri.queryParameters['initialPage'] ?? '',
          );
          return UserPdfViewerScreen(pdfId: pdfId, initialPage: initialPage);
        },
      ),
      GoRoute(
        path: '/cbt/instructions',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final config =
              extra['config'] as ExamConfig? ?? ExamConfig.neet2024();
          final questionPool = extra['questionPool'] as List<Question>? ?? [];
          return CbtInstructionsScreen(
            config: config,
            questionPool: questionPool,
          );
        },
      ),
      GoRoute(
        path: '/cbt',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final config =
              extra['config'] as ExamConfig? ?? ExamConfig.neet2024();
          final questionPool = extra['questionPool'] as List<Question>? ?? [];
          final resumeFrom = extra['resumeCheckpoint'] as ExamCheckpoint?;
          return CbtTestScreen(
            config: config,
            questionPool: questionPool,
            resumeFrom: resumeFrom,
          );
        },
      ),
      GoRoute(
        path: '/cbt/result',
        // Guard against a hot-restart / deep-link with no result payload: the
        // screen's fields are non-nullable, so redirect home instead of crashing.
        redirect: (context, state) {
          final args = state.extra as Map<String, dynamic>?;
          if (args == null ||
              args['attempt'] == null ||
              args['analytics'] == null) {
            return '/';
          }
          return null;
        },
        builder: (_, state) {
          final args = state.extra as Map<String, dynamic>;
          return CbtResultScreen(
            attempt: args['attempt'] as QuizAttempt,
            analytics: args['analytics'] as TestAnalytics,
            questions: args['questions'] as List<Question>?,
            answersByIndex: args['answersByIndex'] as Map<int, String?>?,
          );
        },
      ),
      GoRoute(
        path: '/cbt/replay',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final config =
              extra['config'] as ExamConfig? ?? ExamConfig.neet2024();
          final questionPool = extra['questionPool'] as List<Question>? ?? [];
          return CbtTestScreen(config: config, questionPool: questionPool);
        },
      ),
      GoRoute(
        path: '/flashcards/generate',
        builder: (_, state) => FlashcardGenerateScreen(
          request: state.extra is FlashcardGenerationRequest
              ? state.extra as FlashcardGenerationRequest
              : null,
        ),
      ),
      GoRoute(
        path: '/flashcards/study',
        builder: (_, _) => const FlashcardStudyScreen(),
      ),
      GoRoute(path: '/error-book', builder: (_, _) => const ErrorBookScreen()),
      GoRoute(
        path: '/bookmarks',
        builder: (_, _) => const BookmarksDashboard(),
      ),
      GoRoute(
        path: '/mark-booster',
        builder: (_, _) => const MarkBoosterScreen(),
      ),
      GoRoute(
        path: '/chat',
        builder: (_, state) {
          final initialMessage = state.uri.queryParameters['initialMessage'];
          return ChatbotScreen(initialMessage: initialMessage);
        },
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: '/settings/import',
        builder: (_, _) => const ImportQuestionsScreen(),
      ),
      GoRoute(path: '/study-plan', builder: (_, _) => const StudyPlanScreen()),
      GoRoute(
        path: '/study-modules',
        builder: (_, state) {
          final subjectId = state.uri.queryParameters['subjectId'];
          return AllenStudyModuleScreen(initialSubjectId: subjectId);
        },
      ),
      GoRoute(
        path: '/study-modules/chapter',
        builder: (_, state) {
          final subjectId = state.uri.queryParameters['subjectId'] ?? '';
          final chapterName = state.uri.queryParameters['chapterName'] ?? '';
          final topicId = state.uri.queryParameters['topicId'] ?? '';
          return AllenChapterDetailScreen(
            subjectId: subjectId,
            chapterName: chapterName,
            topicId: topicId,
          );
        },
      ),
      // Chapter module routes
      GoRoute(
        path: '/chapter/:chapterId',
        builder: (_, state) {
          final chapterId = state.pathParameters['chapterId']!;
          return ChapterLandingScreen(chapterId: chapterId);
        },
      ),
      GoRoute(
        path: '/chapter/:chapterId/lesson/:lessonId',
        builder: (_, state) {
          final chapterId = state.pathParameters['chapterId']!;
          final lessonId = state.pathParameters['lessonId']!;
          return LessonScreen(chapterId: chapterId, lessonId: lessonId);
        },
      ),
      GoRoute(
        path: '/chapter/:chapterId/quiz',
        builder: (_, state) {
          final chapterId = state.pathParameters['chapterId']!;
          return ChapterQuizScreen(chapterId: chapterId);
        },
      ),
      GoRoute(
        path: '/dpp/neet',
        builder: (_, _) {
          return const DppNeetScreen();
        },
      ),
      GoRoute(
        path: '/dpp/attempt',
        redirect: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          if (extra == null || extra['dppResult'] == null) return '/';
          return null;
        },
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>;
          final dppResult = extra['dppResult'] as DppResult;
          final durationMinutes = extra['durationMinutes'] as int? ?? 20;
          return DppAttemptScreen(
            dppResult: dppResult,
            durationMinutes: durationMinutes,
          );
        },
      ),
      GoRoute(
        path: '/dpp/:subject',
        builder: (_, state) {
          final subject = state.pathParameters['subject'] ?? 'physics';
          return DppScreen(subject: subject);
        },
      ),
      // Hidden until wired to a real downloader (see FeatureFlags.pyqDownloads).
      // The redirect keeps a deep link from opening the fake screen.
      GoRoute(
        path: '/pyq',
        redirect: (_, _) => pyqRouteRedirect(),
        builder: (_, _) => const PyqDownloadScreen(),
      ),
      GoRoute(path: '/test', redirect: (_, _) => '/tests'),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
