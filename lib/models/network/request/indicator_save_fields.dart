class IndicatorSaveFields {
  final String? parentId;
  final int? order;
  final String? name;

  IndicatorSaveFields({
    this.parentId,
    this.order,
    this.name,
  });

  Map<String, String> toMap() {
    final Map<String, String> map = {};
    if (parentId != null) map['parent_id'] = parentId!;
    if (order != null) map['order'] = order!.toString();
    if (name != null) map['name'] = name!;
    return map;
  }
}
