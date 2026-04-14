import 'response_field.dart';
import 'behaviour_key.dart';
import 'period_key.dart';

class IndicatorRequest {
  final DateTime periodStart;
  final DateTime periodEnd;
  final PeriodKey periodKey;
  final int requestedMoId;
  final Set<BehaviourKey> behaviourKeys;
  final bool withResult;
  final Set<ResponseField> responseFields;
  final int authUserId;

  IndicatorRequest({
    required this.periodStart,
    required this.periodEnd,
    required this.periodKey,
    required this.requestedMoId,
    required this.behaviourKeys,
    required this.withResult,
    required this.responseFields,
    required this.authUserId,
  });

  String _formatDate(DateTime date) => date.toIso8601String().split('T').first;

  Map<String, dynamic> toMap() {
    return {
      'period_start': _formatDate(periodStart),
      'period_end': _formatDate(periodEnd),
      'period_key': periodKey.value,
      'requested_mo_id': requestedMoId.toString(),
      'behaviour_key': behaviourKeys.map((key) => key.value).join(','),
      'with_result': withResult.toString(),
      'response_fields': responseFields.map((field) => field.value).join(','),
      'auth_user_id': authUserId.toString(),
    };
  }
}
