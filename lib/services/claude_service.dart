import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/chat_message.dart';
import '../models/financial_profile.dart';
import '../models/vault_score.dart';

class ClaudeService {
  ClaudeService._();
  static final ClaudeService instance = ClaudeService._();

  static SupabaseClient get _client => Supabase.instance.client;

  Future<String> sendMessage({
    required List<ChatMessage> messages,
    required FinancialProfile profile,
    VaultScore? score,
  }) async {
    final response = await _client.functions.invoke(
      'claude-proxy',
      body: {
        'messages': messages.map((m) => m.toApiMessage()).toList(),
        'profile': {
          ...profile.toMap(),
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
