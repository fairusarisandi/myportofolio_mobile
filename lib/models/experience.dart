import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    required this.description,
    required this.startedAt,
    this.category = 'full-time',
    this.thumbnail,
    this.endedAt,
    this.id,
    this.categoryDisplay = '',
    this.isOngoing = false,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;
  final String category;
  final String? thumbnail;
  @JsonKey(toJson: formatApiDate)
  final DateTime startedAt;
  @JsonKey(toJson: _optionalApiDate)
  final DateTime? endedAt;
  @JsonKey(includeToJson: false)
  final String categoryDisplay;
  @JsonKey(includeToJson: false)
  final bool isOngoing;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}

String formatApiDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

String? _optionalApiDate(DateTime? date) =>
    date == null ? null : formatApiDate(date);
