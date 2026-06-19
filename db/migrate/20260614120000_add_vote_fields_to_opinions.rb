class AddVoteFieldsToOpinions < ActiveRecord::Migration[8.1]
  def change
    add_column :opinions, :top_advantage, :text
    add_column :opinions, :top_disadvantage, :text
  end
end
