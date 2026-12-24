class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.references :mosque, null: false, foreign_key: true
      t.string :name, null: false
      t.string :email_address, null: false
      t.string :password_digest, null: false
      t.string :role, null: false, default: "officer"
      t.boolean :active, null: false, default: true
      t.string :locale, null: false, default: "id"

      t.timestamps
    end
    add_index :users, :email_address, unique: true
  end
end
