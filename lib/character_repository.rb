require_relative 'database'

Database.create_table
class CharacterRepository
  def self.insert(character)
    connec = Database.connection
    sql = 'INSERT INTO characters (fullname, nickname, house) VALUES ($1, $2, $3)'
    connec.exec_params(sql, [
      character['fullName'],
      character['nickname'] || character['fullName'],
      character['hogwartsHouse']
    ])
    end

    def self.all
      connec = Database.connection
      res = connec.exec('SELECT * FROM characters ORDER BY fullname')
      res.map { |row| row }
    end

  def self.find_by_name(name)
    connec = Database.connection
    res = connec.exec_params("SELECT * FROM characters WHERE fullname ILIKE $1", ["%#{name}%"])
    res.map { |row| row }
  end

  def self.delete_all
    connec = Database.connection
    connec.exec('DELETE FROM characters')
  end
end