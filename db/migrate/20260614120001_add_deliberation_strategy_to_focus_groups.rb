class AddDeliberationStrategyToFocusGroups < ActiveRecord::Migration[8.1]
  def change
    add_column :focus_groups, :deliberation_strategy, :integer, default: 0, null: false
  end
end
