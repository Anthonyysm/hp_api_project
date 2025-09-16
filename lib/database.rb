require 'pg'

# A classe Database em Ruby contém um método 'connection' que estabelece uma
# conexão com um banco de dados PostgreSQL.
class Database
  def self.connection
    @connection ||= PG.connect(
      dbname: 'hp_api_db',
      user: 'postgres',
      password: '',
      host: '127.0.0.1',
      port: 5432,
    )
  end

  def self.create_table
    sql = <<-SQL
      CREATE TABLE IF NOT EXISTS characters(
        id SERIAL PRIMARY KEY,
        fullname TEXT NOT NULL,
        nickname TEXT NOT NULL,
        house TEXT
      );
    SQL
    connection.exec(sql)
  end
end
