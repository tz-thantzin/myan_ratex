import 'package:equatable/equatable.dart';

class Forex extends Equatable {
  final String timestamp;
  final Map<String, String> rates;

  const Forex({required this.timestamp, required this.rates});

  @override
  List<Object?> get props => <Object?>[timestamp, rates];

  @override
  bool get stringify => true; // enables toString() for debug
}
