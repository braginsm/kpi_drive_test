import 'period_key.dart';
import 'indicator_save_fields.dart';

class SaveIndicatorFieldRequest {
  final DateTime periodStart;
  final DateTime periodEnd;
  final PeriodKey periodKey;
  final String indicatorToMoId;
  final int authUserId;

  final IndicatorSaveFields fieldsToSave;

  SaveIndicatorFieldRequest({
    required this.periodStart,
    required this.periodEnd,
    required this.periodKey,
    required this.indicatorToMoId,
    required this.authUserId,
    required this.fieldsToSave,
  });

  String _formatDate(DateTime date) => date.toIso8601String().split('T').first;

  List<MapEntry<String, String>> toFormDataEntries() {
    final entries = <MapEntry<String, String>>[
      MapEntry('period_start', _formatDate(periodStart)),
      MapEntry('period_end', _formatDate(periodEnd)),
      MapEntry('period_key', periodKey.value),
      MapEntry('indicator_to_mo_id', indicatorToMoId),
      MapEntry('auth_user_id', authUserId.toString()),
    ];

    fieldsToSave.toMap().forEach((name, value) {
      entries.add(MapEntry('field_name', name));
      entries.add(MapEntry('field_value', value));
    });

    return entries;
  }
}
