class CreateStatusChanges < ActiveRecord::Migration[7.1]
  def change
    create_table :status_changes do |t|
      t.references :maintenance_request, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :from_status
      t.string :to_status
      t.text :note

      t.timestamps
    end
  end
end
