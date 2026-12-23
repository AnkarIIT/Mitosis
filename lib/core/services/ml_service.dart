import 'ml_service_base.dart';

export 'ml_service_base.dart' show MLService;

/// Scoring uses the keyword + string-overlap fallbacks from
/// `ml_service_base.dart`.
///
/// HISTORY: this used to load a TensorFlow Lite sentence encoder via
/// `tflite_flutter` on native platforms. The model file
/// (`assets/ml/sentence_encoder.tflite`) was never shipped, so the
/// interpreter was always null and scoring always fell back to string
/// overlap — removing TFLite changes no behavior, it just drops a
/// discontinued native dependency. Revisit if a real embedding model
/// is bundled.
class _FallbackMLService extends MLService {}

/// Public factory for the platform-appropriate ML service.
MLService createMLService() => _FallbackMLService();
