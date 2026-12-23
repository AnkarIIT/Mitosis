import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../services/biometric_service.dart';
import '../services/ncert_book_download_service.dart';
import '../services/notification_service.dart';
import '../models/batch_model.dart';
import '../services/gemini_proxy_service.dart';

import '../services/batch_service.dart';
import '../services/exam_checkpoint_service.dart';
import '../services/pyq_downloader_service.dart';
import '../services/pyq_import_service.dart';
import '../services/quiz_session_service.dart';
import '../services/question_generation_service.dart';
import '../services/dpp_streak_service.dart';
import '../services/exam_blueprint_service.dart';
import '../services/email_service.dart';
import '../database/question_repository.dart';
import '../services/auth_service.dart';
import 'core_providers.dart';
import 'current_user_provider.dart';

final biometricServiceProvider = Provider<BiometricService>((ref) {
  return BiometricService();
});

// Configuration is derived from the compile-time SUPABASE_URL, so there is
// nothing to load asynchronously. The previous `loadConfig()` call was removed
// with the SharedPreferences backend URL it used to read — that URL was never
// written by any screen, which is why mail could never actually be delivered.
final emailServiceProvider = Provider<EmailService>((ref) {
  final service = EmailService();
  ref.onDispose(service.dispose);
  return service;
});

final authServiceProvider = Provider<AuthService>((ref) {
  final database = ref.watch(databaseProvider);
  final emailService = ref.watch(emailServiceProvider);
  return AuthService(database, emailService);
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final geminiProxyServiceProvider = Provider<GeminiProxyService?>((ref) {
  if (!AppConfig.enableAiProxy) return null;
  return GeminiProxyService();
});

/// Hourly AI quota snapshot backing the meter in the Create Flashcards sheet.
///
/// `null` when the proxy is off or the lookup failed — the meter hides itself
/// rather than showing an invented number.
final aiUsageProvider = FutureProvider<GeminiUsage?>((ref) async {
  final proxy = ref.watch(geminiProxyServiceProvider);
  if (proxy == null || !proxy.isConfigured) return null;
  return proxy.getUsage();
});

final batchServiceProvider = StateNotifierProvider<BatchService, UserBatch?>((
  ref,
) {
  return BatchService();
});

final examCheckpointServiceProvider = Provider<ExamCheckpointService>((ref) {
  // Scoped per user so one account's in-progress mock is never surfaced to
  // the next account to sign in on this device.
  final userId = ref.watch(currentLocalUserIdProvider) ?? guestOwnerId;
  return ExamCheckpointService(userId: userId);
});

/// Presence + payload of an in-progress CBT attempt, backing the "Resume Mock
/// Test" card. Invalidate after a test is submitted or discarded to refresh.
final activeCbtCheckpointProvider = FutureProvider<ExamCheckpoint?>((
  ref,
) async {
  final service = ref.watch(examCheckpointServiceProvider);
  return service.read();
});

final pyqDownloaderProvider = Provider<PyqDownloaderService>((ref) {
  final database = ref.watch(databaseProvider);
  final repo = QuestionRepository(database);
  return PyqDownloaderService(repo);
});

final pyqImportServiceProvider = Provider<PyqImportService>((ref) {
  final database = ref.watch(databaseProvider);
  return PyqImportService(QuestionRepository(database));
});

final quizSessionServiceProvider = Provider<QuizSessionService>((ref) {
  final database = ref.watch(databaseProvider);
  return QuizSessionService(database);
});

final questionGenerationServiceProvider = Provider<QuestionGenerationService?>((
  ref,
) {
  final gemini = ref.watch(geminiServiceProvider);
  return QuestionGenerationService(gemini);
});

final dppStreakServiceProvider = Provider<DppStreakService>((ref) {
  final database = ref.watch(databaseProvider);
  return DppStreakService(database);
});

final examBlueprintServiceProvider = Provider<ExamBlueprintService>((ref) {
  return ExamBlueprintService();
});

final ncertBookDownloadServiceProvider = Provider<NcertBookDownloadService>(
  (ref) => NcertBookDownloadService(),
);
