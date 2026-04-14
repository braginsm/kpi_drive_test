enum ResponseField {
  name,
  indicatorToMoId('indicator_to_mo_id'),
  parentId('parent_id'),
  order;

  final String? _value;

  const ResponseField([this._value]);

  String get value => _value ?? this.name;
}
