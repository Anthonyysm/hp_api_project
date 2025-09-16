# Harry Potter API Ruby Project

## Descrição

Este projeto em **Ruby** consome a **PotterAPI** para importar informações de personagens da saga **Harry Potter**, armazenando os dados em um **banco PostgreSQL**.  
O objetivo é praticar:

- Consumo de APIs REST com **HTTParty**  
- Persistência de dados com **PostgreSQL**  
- Programação orientada a objetos em **Ruby**

No projeto, foram utilizados apenas os **personagens**, mas a PotterAPI também fornece endpoints para **livros, feitiços e casas**.

---

## Tecnologias utilizadas

- Ruby 3.4.5  
- PostgreSQL  
- Gems:
  - [pg](https://github.com/ged/ruby-pg) → conexão com PostgreSQL  
  - [httparty](https://github.com/jnunemaker/httparty) → requisições HTTP  

## 1. Conexão com o Banco PostgreSQL

A conexão com o banco é feita usando a gem `pg`. O arquivo responsável é `lib/database.rb`.  

Exemplo de conexão:

```ruby
require 'pg'

class Database
  def self.connection
    @connection ||= PG.connect(
      dbname: 'hp_api_db',      # Nome do banco criado
      user: 'SEU_USUARIO',      # Usuário do PostgreSQL
      password: 'SUA_SENHA',    # Senha do usuário
      host: '127.0.0.1',        # Host do servidor PostgreSQL
      port: 5432                # Porta padrão do PostgreSQL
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
```

> O método `create_table` cria a tabela `characters` se ela ainda não existir.

---

## 2. Consumo da API

A API utilizada é a **PotterAPI**. Para consumir a API, utilizamos a gem `httparty`.  

Arquivo `lib/api_client.rb`:

```ruby
require 'httparty'

class ApiClient
  API_URL = 'https://hp-api.onrender.com/api/characters'

  def fetch_characters
    response = HTTParty.get(API_URL)
    if response.code == 200
      response.parsed_response
    else
      puts "Erro ao acessar a API: #{response.code}"
      []
    end
  end
end
```

- `fetch_characters` retorna um array de hashes com os personagens.  
- Cada personagem possui atributos como `fullName`, `nickname`, `hogwartsHouse`, entre outros.

---

## 3. Persistência de Dados

O arquivo `lib/character_repository.rb` gerencia a persistência no banco:

```ruby
require_relative 'database'

class CharacterRepository
  def self.insert(character)
    conn = Database.connection
    sql = 'INSERT INTO characters (fullname, nickname, house) VALUES ($1, $2, $3)'
    conn.exec_params(sql, [
      character['fullName'],
      character['nickname'],
      character['hogwartsHouse']
    ])
  end

  def self.all
    conn = Database.connection
    res = conn.exec('SELECT * FROM characters ORDER BY fullname')
    res.map { |row| row }
  end

  def self.find_by_name(name)
    conn = Database.connection
    res = conn.exec_params(
      "SELECT * FROM characters WHERE fullname ILIKE $1", 
      ["%#{name}%"]
    )
    res.map { |row| row }
  end

  def self.delete_all
    conn = Database.connection
    conn.exec('DELETE FROM characters')
  end
end
```

---

## 4. Consultando os Dados

No arquivo `app.rb`, a classe `MyApp` organiza as funcionalidades:

```ruby
require_relative 'lib/api_client'
require_relative 'lib/character_repository'

class MyApp
  def initialize
    @api = ApiClient.new
  end

  def importar_personagens
    personagens = @api.fetch_characters
    personagens.each { |p| CharacterRepository.insert(p) }
    puts "✅ Personagens importados com sucesso!"
  end

  def listar_personagens
    CharacterRepository.all.each do |c|
      puts "ID: #{c['id']} | Nome: #{c['fullname']} | Apelido: #{c['nickname']} | Casa: #{c['house']}"
    end
  end

  def buscar_personagens(nome)
    resultados = CharacterRepository.find_by_name(nome)
    puts "🔍 Foram encontrados #{resultados.size} personagem(s) com '#{nome}':"
    resultados.each do |c|
      puts "ID: #{c['id']} | Nome: #{c['fullname']} | Apelido: #{c['nickname']} | Casa: #{c['house']}"
    end
  end

  def deletar_personagens
    CharacterRepository.delete_all
    puts "🗑️ Todos os personagens foram apagados!"
  end
end

# Exemplo de uso:
if __FILE__ == $0
  app = MyApp.new
  app.deletar_personagens      # Apaga todos os personagens
  app.importar_personagens     # Importa personagens da API
  app.listar_personagens       # Lista todos
  app.buscar_personagens("Harry")  # Busca por nome
end
```