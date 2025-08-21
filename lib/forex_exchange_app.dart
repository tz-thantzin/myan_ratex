import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;

import 'data/data_sources/exchange_rate_datasource.dart';
import 'data/repositories/exchange_rate_impl.dart';
import 'domain/usecases/exchange_rate_usecase.dart';
import 'presentation/blocs/latest_exchange_rate_bloc.dart';
import 'presentation/screens/latest_exchange_rate/lastest_exchange_rate_view.dart';

class ForexExchangeApp extends StatefulWidget {
  const ForexExchangeApp({required http.Client client, super.key})
    : httpClient = client;
  final http.Client httpClient;

  @override
  State<ForexExchangeApp> createState() => _ForexExchangeAppState();
}

class _ForexExchangeAppState extends State<ForexExchangeApp> {
  @override
  void dispose() {
    super.dispose();
    widget.httpClient.close();
  }

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (BuildContext context, Orientation orientation) {
        return ScreenUtilInit(
          designSize: orientation == Orientation.portrait
              ? const Size(390, 844)
              : const Size(844, 390),
          minTextAdapt: true,
          builder: (BuildContext context, Widget? child) => MaterialApp(
            title: 'Forex Rates',
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
            ),
            themeMode: ThemeMode.light,
            debugShowCheckedModeBanner: false,
            builder: (BuildContext context, Widget? child) {
              final MediaQueryData mediaQuery = MediaQuery.of(context);
              return MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: TextScaler.linear(
                    MediaQuery.of(
                      context,
                    ).textScaler.scale(1.0).clamp(0.8, 1.2),
                  ),
                ),
                child: child!,
              );
            },
            home: BlocProvider<LatestExchangeRateBloc>(
              create: (BuildContext context) => LatestExchangeRateBloc(
                latestExchangeRateUseCase: LatestExchangeRateUseCase(
                  ExchangeRateImpl(
                    ExchangeRateDatasource(httpClient: widget.httpClient),
                  ),
                ),
              )..add(FetchLastestExchangeRate()),
              child: LatestExchangeRateView(),
            ),
          ),
        );
      },
    );
  }
}
