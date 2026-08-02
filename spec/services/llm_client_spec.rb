require "rails_helper"

RSpec.describe LlmClient do
  describe "#initialize" do
    it "maps known OpenAI model to openai provider" do
      client = described_class.new(model: "gpt-4o-mini")
      expect(client.model).to eq("gpt-4o-mini")
      expect(client.provider).to eq(:openai)
    end

    it "maps known Gemini model to gemini provider" do
      client = described_class.new(model: "gemini-3.5-flash")
      expect(client.model).to eq("gemini-3.5-flash")
      expect(client.provider).to eq(:gemini)
    end

    it "raises UnknownModelError for an unrecognized model" do
      expect { described_class.new(model: "llama-3-70b") }
        .to raise_error(LlmClient::UnknownModelError, /llama-3-70b/)
    end
  end

  describe "#ask", :vcr do
    it "executes an OpenAI call and returns content" do
      client = described_class.new(model: "gpt-4o-mini")
      response = client.ask("Odpowiedz jednym slowem: stolica Polski?")

      expect(response).to be_a(String).or be_a(Hash)
      expect(response.to_s.downcase).to include("warszaw")
    end

    it "executes a Gemini call and returns content" do
      client = described_class.new(model: "gemini-3.5-flash")
      response = client.ask("Odpowiedz jednym slowem: stolica Polski?")

      expect(response.to_s.downcase).to include("warszaw")
    end
  end
end
