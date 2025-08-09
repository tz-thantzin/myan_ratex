import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'forex_bloc_observer.dart';
import 'forex_exchange_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = const ForexBlocObserver();
  http.Client client = http.Client();
  runApp(ForexExchangeApp(client: client));
}
