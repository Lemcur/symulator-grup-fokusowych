class FocusGroup < ApplicationRecord
  DEMOGRAPHIC_SCHEMA = {
    "wiek" => {
      label: "Wiek",
      buckets: ["18-24", "25-34", "35-44", "45-54", "55-64", "65+"]
    },
    "plec" => {
      label: "Płeć",
      buckets: ["kobieta", "mezczyzna", "inna"],
      bucket_labels: {
        "mezczyzna" => "mężczyzna"
      }
    },
    "status_zawodowy" => {
      label: "Status zawodowy",
      buckets: [
        "pracujacy",
        "wlasna_dzialalnosc",
        "bezrobotny",
        "student",
        "emeryt",
        "urlop_macierzynski",
        "urlop_wychowawczy"
      ],
      bucket_labels: {
        "pracujacy" => "pracujący",
        "wlasna_dzialalnosc" => "własna działalność",
        "urlop_macierzynski" => "urlop macierzyński"
      }
    },
    "wyksztalcenie" => {
      label: "Wykształcenie",
      buckets: [
        "podstawowe",
        "zawodowe",
        "srednie",
        "wyzsze_licencjat",
        "wyzsze_magister",
        "wyzsze_doktorat"
      ],
      bucket_labels: {
        "srednie" => "średnie",
        "wyzsze_licencjat" => "wyższe (licencjat)",
        "wyzsze_magister" => "wyższe (magister)",
        "wyzsze_doktorat" => "wyższe (doktorat)"
      }
    },
    "dochod" => {
      label: "Dochód (netto/mies.)",
      buckets: [
        "ponizej_3000",
        "3000_5000",
        "5000_8000",
        "8000_12000",
        "powyzej_12000"
      ],
      bucket_labels: {
        "ponizej_3000" => "poniżej 3000 zł",
        "3000_5000" => "3000-5000 zł",
        "5000_8000" => "5000-8000 zł",
        "8000_12000" => "8000-12000 zł",
        "powyzej_12000" => "powyżej 12000 zł"
      }
    },
    "sytuacja_rodzinna" => {
      label: "Sytuacja rodzinna",
      buckets: [
        "singiel",
        "w_zwiazku_bez_dzieci",
        "w_zwiazku_male_dzieci",
        "w_zwiazku_dzieci_szkolne",
        "w_zwiazku_dorosle_dzieci",
        "samotny_rodzic",
        "owdowialy"
      ],
      bucket_labels: {
        "w_zwiazku_bez_dzieci" => "w związku, bez dzieci",
        "w_zwiazku_male_dzieci" => "w związku, małe dzieci",
        "w_zwiazku_dzieci_szkolne" => "w związku, dzieci szkolne",
        "w_zwiazku_dorosle_dzieci" => "w związku, dorosłe dzieci",
        "owdowialy" => "owdowiały"
      }
    },
    "miejsce_zamieszkania" => {
      label: "Miejsce zamieszkania",
      buckets: ["wies", "male_miasto", "srednie_miasto", "duze_miasto"],
      bucket_labels: {
        "wies" => "wieś",
        "male_miasto" => "małe miasto",
        "srednie_miasto" => "średnie miasto",
        "duze_miasto" => "duże miasto"
      }
    }
  }.freeze

  def self.bucket_label(dimension, bucket)
    DEMOGRAPHIC_SCHEMA.dig(dimension, :bucket_labels, bucket) || bucket.to_s.tr("_", " ")
  end

  belongs_to :product
  belongs_to :user

  has_many :personas, dependent: :destroy
  has_many :opinions, through: :personas
  has_one :chairman, dependent: :destroy
  has_one :recommendation, dependent: :destroy

  enum :status, {
    pending: 0,
    generating_personas: 1,
    collecting_opinions: 2,
    deliberating: 3,
    synthesizing: 4,
    completed: 5,
    failed: 6,
    awaiting_review: 7
  }

  enum :generation_mode, {
    proportions: 0,
    slots: 1
  }

  enum :persona_generator, {
    llm_single_pass: 0,
    llm_two_pass: 1
  }

  enum :deliberation_strategy, {
    revise_only: 0,
    revise_and_vote: 1
  }

  validates :name, presence: true
  validates :sample_size, numericality: { only_integer: true, greater_than: 0 }
  validate :target_demographics_matches_mode

  def expand_slots
    case generation_mode
    when "proportions" then sample_from_proportions
    when "slots"       then expand_explicit_slots
    end
  end

  def progress
    return 0.0 if sample_size.to_i.zero?

    case status
    when "pending", "generating_personas"
      personas.count.to_f / sample_size
    when "awaiting_review"
      1.0
    when "collecting_opinions"
      opinions.where(round: 0).count.to_f / sample_size
    when "deliberating"
      opinions.where(round: 1).count.to_f / sample_size
    when "synthesizing"
      0.95
    when "completed"
      1.0
    else
      0.0
    end
  end

  def all_agents_done?
    opinions.where(round: 0).count >= sample_size
  end

  def all_deliberations_done?
    opinions.where(round: 1).count >= sample_size
  end

  private

  def target_demographics_matches_mode
    return if target_demographics.nil?

    case generation_mode
    when "proportions"
      unless target_demographics.is_a?(Hash)
        errors.add(:target_demographics, "musi być hashem dla trybu proportions")
      end
    when "slots"
      unless target_demographics.is_a?(Array)
        errors.add(:target_demographics, "musi być tablicą dla trybu slots")
        return
      end
      total = target_demographics.sum { |s| s["count"].to_i }
      if total != sample_size
        errors.add(:target_demographics, "suma count (#{total}) musi równać się sample_size (#{sample_size})")
      end
    end
  end

  def sample_from_proportions
    Array.new(sample_size) do
      target_demographics.each_with_object({}) do |(dimension, distribution), slot|
        slot[dimension] = weighted_sample(distribution)
      end
    end
  end

  def expand_explicit_slots
    target_demographics.flat_map do |slot|
      count = slot["count"].to_i
      attrs = slot.except("count")
      Array.new(count) { attrs.dup }
    end
  end

  def weighted_sample(distribution)
    cumulative = 0.0
    roll = rand
    distribution.each do |option, weight|
      cumulative += weight.to_f
      return option if roll < cumulative
    end
    distribution.keys.last
  end
end
