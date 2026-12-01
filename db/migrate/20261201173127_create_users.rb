class CreateUsers < ActiveRecord::Migration[7.1]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :role, null: false, default: "reporter"
      t.string :specialty
      t.references :facility, foreign_key: true

      t.timestamps
    end
    add_index :users, :email, unique: true
  end
end