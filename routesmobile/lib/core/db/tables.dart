import 'package:drift/drift.dart';

/// Última versão de cada rota em execução que veio do servidor (JSON do GET /v1/routes/{id}).
/// A tela mostra esta versão com as mudanças da fila aplicadas por cima.
class RunRoutes extends Table {
  TextColumn get id => text()();
  TextColumn get json => text()();
  DateTimeColumn get savedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Fila de mudanças feitas no celular, esperando o envio para /v1/sync (doc §15, ADR-011).
class OutboxItems extends Table {
  IntColumn get seq => integer().autoIncrement()(); // ordem em que aconteceram
  TextColumn get changeId => text().unique()();
  TextColumn get type => text()(); // route.start | stop.complete | route.finish
  TextColumn get routeId => text()();
  TextColumn get stopId => text().nullable()();
  TextColumn get data => text()(); // JSON
  DateTimeColumn get clientUpdatedAt => dateTime()();
  // Foto do comprovante: arquivo no celular até subir; depois a chave no armazenamento.
  TextColumn get photoPath => text().nullable()();
  TextColumn get photoKey => text().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
}
