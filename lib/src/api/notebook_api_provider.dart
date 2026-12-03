// lib/src/api/notebook_api_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'notebook_api.dart';

part 'notebook_api_provider.g.dart';

@riverpod
NotebookApi notebookApi(NotebookApiRef ref) {
  final supabaseUrl = const String.fromEnvironment('SUPABASE_URL');
  return NotebookApi(
    baseUrl: 'https://${Uri.parse(supabaseUrl).host}/functions/v1',
    getAccessToken: () => Supabase.instance.client.auth.currentSession?.accessToken ?? '',
  );
}
