class CreatePlanningTeamMembers < ActiveRecord::Migration[8.1]
  def change
    create_table :planning_team_members do |t|
      t.references :contract_plan, null: false, foreign_key: true
      t.references :team_member, null: false, foreign_key: true
      t.integer :plan_role

      t.timestamps
    end
    add_index :planning_team_members, [:contract_plan_id, :team_member_id], unique: true, name: "index_planning_team_members_on_plan_and_member"
  end
end
