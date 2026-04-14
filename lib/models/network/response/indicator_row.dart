class IndicatorRow {
  final String name;
  final String indicatorToMoId;
  final String parentId;
  final int order;

  IndicatorRow({
    required this.name,
    required this.indicatorToMoId,
    required this.parentId,
    required this.order,
  });

  factory IndicatorRow.fromJson(Map<String, dynamic> json) {
    return IndicatorRow(
      name: json['name']?.toString() ?? 'Untitled',
      indicatorToMoId: json['indicator_to_mo_id'].toString(),
      parentId: json['parent_id'].toString(),
      order: json['order'] as int? ?? 0,
    );
  }
}
