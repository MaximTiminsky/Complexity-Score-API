# frozen_string_literal: true

require "rails_helper"
require "webmock/rspec"

RSpec.describe ComplexityScore::DictionaryClient do
  it "parses dictionary API response correctly" do
    stub_request(:get, "https://api.dictionaryapi.dev/api/v2/entries/en/happy")
      .to_return(
        status: 200,
        body: [
          {
            word: "happy",
            meanings: [
              partOfSpeech: "verb",
              definitions: [
                {
                  definition: "feeling pleasure",
                  synonyms: [ "content" ],
                  antonyms: [ "sad" ]
                }
              ]
            ]
          } ].to_json,
          headers: { "Content-Type" => "application/json" }
      )

    result = described_class.fetch("happy")

    expect(result[:definitions]).to eq([ "feeling pleasure" ])
    expect(result[:synonyms]).to eq([ "content" ])
    expect(result[:antonyms]).to eq([ "sad" ])
  end
end
