class CreateMaintenanceRequests < ActiveRecord::Migration[7.1]
  def change
    create_table :maintenance_requests do |t|
      t.string :title, null: false
      t.string :location, null: false
      t.text :description, null: false
      t.string :category, null: false, default: "other"
      t.string :priority, null: false, default: "medium"
      t.string :status, null: false, default: "reported"
      t.text :resolution_note
      t.references :facility, null: false, foreign_key: true
      t.references :reporter, null: false, foreign_key: { to_table: :users }
      t.references :assignee, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end