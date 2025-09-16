require 'httparty'

class ApiClient
  include HTTParty
  base_uri 'https://potterapi-fedeperin.vercel.app'

  def fetch_characters
    self.class.get('/pt/characters').parsed_response
  end
end