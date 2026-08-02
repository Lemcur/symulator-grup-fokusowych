FactoryBot.define do
  factory :chairman do
    focus_group
    llm_model { "gpt-5.2" }
    role { "moderator-analityk badań jakościowych" }
  end
end
