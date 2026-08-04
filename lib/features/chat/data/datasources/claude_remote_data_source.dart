import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../shared/data/models/financial_profile_model.dart';
import '../../../../shared/domain/entities/financial_profile.dart';
import '../../../../shared/domain/entities/vault_score.dart';
import '../../domain/entities/chat_message.dart';
import '../models/chat_message_model.dart';

/// Calls the `claude-proxy` Supabase Edge Function, which holds the Claude API
/// key server-side. Returns the assistant's reply text.
class ClaudeRemoteDataSource {
  ClaudeRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<String> sendMessage({
    required List<ChatMessage> messages,
    required FinancialProfile profile,
    VaultScore? score,
  }) async {
    final response = await _client.functions.invoke(
      'claude-proxy',
      body: {
        'messages': messages
            .map((m) => ChatMessageModel.fromEntity(m).toApiMessage())
            .toList(),
        'profile': {
          ...FinancialProfileModel.fromEntity(profile).toMap(),
          if (score != null) 'vault_score': score.score.round(),
        },
      },
    );

    if (response.status != 200) {
      throw Exception('Request failed (${response.status})');
    }

    final data = response.data as Map<String, dynamic>;
    if (data['error'] != null) throw Exception(data['error']);
    return data['content'] as String;
  }
}
