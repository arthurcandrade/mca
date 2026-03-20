class CreateTeamMembers < ActiveRecord::Migration[8.1]
  def change
    create_table :team_members do |t|
      t.string :name
      t.string :registration
      t.string :email
      t.boolean :active, default: true, null: false
      t.references :job_title, null: false, foreign_key: true
      t.references :department, null: false, foreign_key: true

      t.timestamps
    end
    add_index :team_members, :registration, unique: true
    add_index :team_members, :email, unique: true
  end
end
