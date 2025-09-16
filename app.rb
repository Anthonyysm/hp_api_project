require_relative 'lib/api_client'
require_relative 'lib/character_repository'

class MyApp
  def initialize
    @api = ApiClient.new
  end

  def importar_personagens
    personagens = @api.fetch_characters
    personagens.each do |p|
      CharacterRepository.insert(p)
    end
    puts "✅ Personagens importados com sucesso!"
  end

  def listar_personagens
    puts "\n📋 Lista de personagens salvos:"
    CharacterRepository.all.each do |c|
      puts "ID: #{c['id']} | Nome: #{c['fullname']} | Apelido: #{c['nickname']} | Casa: #{c['house']}"
    end
  end

  def buscar_personagens(nome)
    resultados = CharacterRepository.find_by_name(nome)
    puts "🔎Resultados encontrados #{resultados.size} personagens com '#{nome}':"
    resultados.each do |c|
      puts "🟢ID: #{c['id']} | Nome: #{c['fullname']} | Casa: #{c['house']}"
      end
    end

  def deletar_personagens
  CharacterRepository.delete_all
  puts "Todos os personagens foram apagados! 🗑️"
  end
end



if __FILE__ == $0
  app = MyApp.new
  app.importar_personagens
  app.listar_personagens
  app.buscar_personagens('H')
  app.deletar_personagens
end
