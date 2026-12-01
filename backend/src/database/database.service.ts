import {
  Inject,
  Injectable,
  Logger,
  type OnModuleDestroy,
  type OnModuleInit,
} from '@nestjs/common';
import { Pool, type QueryResult, type QueryResultRow } from 'pg';
import { loadSql } from '../api/sql-loader.js';

/** Consulta de diagnóstico em api/sql/health-check.sql (todo SQL da aplicação fica em arquivos .sql). */
const healthSql = loadSql('health-check.sql');

@Injectable()
export class DatabaseService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(DatabaseService.name);

  constructor(@Inject(Pool) private readonly pool: Pool) {}

  async onModuleInit(): Promise<void> {
    await this.ping();
    this.logger.log('Conexão com PostgreSQL estabelecida.');
  }

  /** Executa health-check.sql; rejeita se o banco estiver inacessível. */
  async ping(): Promise<void> {
    await this.query(healthSql);
  }

  query<Row extends QueryResultRow = QueryResultRow>(
    sql: string,
    values: unknown[] = [],
  ): Promise<QueryResult<Row>> {
    return this.pool.query<Row>(sql, values);
  }

  connect() {
    return this.pool.connect();
  }

  async onModuleDestroy(): Promise<void> {
    await this.pool.end();
  }
}
