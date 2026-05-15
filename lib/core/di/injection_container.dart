// lib/core/di/injection_container.dart

// Layer: core — GetIt service locator wiring (BLoCs, use cases, repos, sources).

import 'package:get_it/get_it.dart';
import 'package:scanner/features/card_scanner/data/datasources/card_ocr_datasource.dart';
import 'package:scanner/features/card_scanner/data/datasources/card_ocr_datasource_impl.dart';
import 'package:scanner/features/card_scanner/data/parsers/card_parser.dart';
import 'package:scanner/features/card_scanner/data/repositories/card_repository_impl.dart';
import 'package:scanner/features/card_scanner/domain/repositories/card_repository.dart';
import 'package:scanner/features/card_scanner/domain/usecases/parse_card_usecase.dart';
import 'package:scanner/features/card_scanner/presentation/bloc/card_scanner_bloc.dart';
import 'package:scanner/features/home/presentation/bloc/scan_history_bloc.dart';
import 'package:scanner/features/passbook_scanner/data/datasources/passbook_ocr_datasource.dart';
import 'package:scanner/features/passbook_scanner/data/datasources/passbook_ocr_datasource_impl.dart';
import 'package:scanner/features/passbook_scanner/data/parsers/passbook_parser.dart';
import 'package:scanner/features/passbook_scanner/data/repositories/passbook_repository_impl.dart';
import 'package:scanner/features/passbook_scanner/domain/repositories/passbook_repository.dart';
import 'package:scanner/features/passbook_scanner/domain/usecases/parse_passbook_usecase.dart';
import 'package:scanner/features/passbook_scanner/presentation/bloc/passbook_scanner_bloc.dart';

/// Global service locator.
final GetIt sl = GetIt.instance;

/// Registers app dependencies. Call from `main` before `runApp`.
Future<void> configureDependencies() async {
  // ── DataSources ───
  sl.registerLazySingleton<CardOcrDataSource>(CardOcrDataSourceImpl.new);
  sl.registerLazySingleton<PassbookOcrDataSource>(PassbookOcrDataSourceImpl.new);

  // ── Parsers (pure logic; injectable wrappers) ───
  sl.registerLazySingleton<CardParser>(() => const CardParser());
  sl.registerLazySingleton<PassbookParser>(() => const PassbookParser());

  // ── Repositories ───
  sl.registerLazySingleton<CardRepository>(
    () => CardRepositoryImpl(
      ocrDataSource: sl<CardOcrDataSource>(),
      cardParser: sl<CardParser>(),
    ),
  );
  sl.registerLazySingleton<PassbookRepository>(
    () => PassbookRepositoryImpl(
      ocrDataSource: sl<PassbookOcrDataSource>(),
      passbookParser: sl<PassbookParser>(),
    ),
  );

  // ── UseCases ───
  sl.registerLazySingleton<ParseCardUseCase>(
    () => ParseCardUseCase(sl<CardRepository>()),
  );
  sl.registerLazySingleton<ParsePassbookUseCase>(
    () => ParsePassbookUseCase(sl<PassbookRepository>()),
  );

  // ── BLoCs ───
  sl.registerLazySingleton<ScanHistoryBloc>(ScanHistoryBloc.new);
  sl.registerFactory<CardScannerBloc>(
    () => CardScannerBloc(parseCardUseCase: sl<ParseCardUseCase>()),
  );
  sl.registerFactory<PassbookScannerBloc>(
    () => PassbookScannerBloc(
      parsePassbookUseCase: sl<ParsePassbookUseCase>(),
    ),
  );
}
