# frozen_string_literal: true

module ComplexityScore
  class DictionaryClient
    BASE_URL = "https://api.dictionaryapi.dev/api/v2/entries/en"

    def self.fetch(word)
      response = HTTP.get("#{BASE_URL}/#{word}")
      raise "API Error" unless response.status.success?

      json = response.parse
      definitions = []
      synonyms = []
      antonyms = []

      json.each do |entry|
        entry["meanings"]&.each do |meaning|
          meaning["definitions"]&.each do |d|
            definitions << d["definition"]
            synonyms  += d["synonyms"] if d["synonyms"]
            antonyms  += d["antonyms"] if d["antonyms"]
          end
        end
      end

      {
        definitions: definitions,
        synonyms: synonyms,
        antonyms: antonyms
      }
    end
  end
end
