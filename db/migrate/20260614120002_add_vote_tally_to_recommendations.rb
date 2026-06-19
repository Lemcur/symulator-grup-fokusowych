class AddVoteTallyToRecommendations < ActiveRecord::Migration[8.1]
  def change
    add_column :recommendations, :top_advantages, :jsonb, default: []
    add_column :recommendations, :top_disadvantages, :jsonb, default: []
  end
end
