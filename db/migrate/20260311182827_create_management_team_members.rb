class CreateManagementTeamMembers < ActiveRecord::Migration[8.1]
  def change
    create_table :management_team_members do |t|
      t.references :contract, null: false, foreign_key: true
      t.references :team_member, null: false, foreign_key: true
      t.references :contract_management_role, null: false, foreign_key: true

      t.timestamps
    end
  end
end
