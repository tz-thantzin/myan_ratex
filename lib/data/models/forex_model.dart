import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/forex.dart';

part 'forex_model.g.dart';

@JsonSerializable()
class ForexModel extends Forex {
  const ForexModel({required super.timestamp, required super.rates});

  /// The API sends the timestamp as a number. The app keeps it as text.
  factory ForexModel.fromJson(Map<String, dynamic> json) =>
      _$ForexModelFromJson(<String, dynamic>{
        ...json,
        'timestamp': '${json['timestamp'] ?? ''}',
      });

  Map<String, dynamic> toJson() => _$ForexModelToJson(this);
}
