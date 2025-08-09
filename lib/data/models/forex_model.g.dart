// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'forex_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ForexModel _$ForexModelFromJson(Map<String, dynamic> json) => ForexModel(
  timestamp: json['timestamp'] as String,
  rates: Map<String, String>.from(json['rates'] as Map),
);

Map<String, dynamic> _$ForexModelToJson(ForexModel instance) =>
    <String, dynamic>{'timestamp': instance.timestamp, 'rates': instance.rates};
