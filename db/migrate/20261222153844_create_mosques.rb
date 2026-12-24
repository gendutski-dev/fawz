class CreateMosques < ActiveRecord::Migration[8.1]
  def change
    create_table :mosques do |t|
      t.string :name, null: false
      t.text :address

      t.timestamps
    end
  end
end
