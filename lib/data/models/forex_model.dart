import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/forex.dart';

part 'forex_model.g.dart';

@JsonSerializable()
class ForexModel extends Forex {
  const ForexModel({required super.timestamp, required super.rates});

  factory ForexModel.fromJson(Map<String, dynamic> json) =>
      _$ForexModelFromJson(json);
  Map<String, dynamic> toJson() => _$ForexModelToJson(this);
}
