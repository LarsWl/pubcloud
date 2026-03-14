class CreateFolders < ActiveRecord::Migration[8.1]
  def change
    create_table :folders do |t|
      t.string   :name,      null: false
      t.bigint   :owner_id,  null: false
      t.bigint   :parent_id
      t.datetime :deleted_at

      t.timestamps
    end

    add_index :folders, :owner_id
    add_index :folders, [ :parent_id, :deleted_at ]
    add_foreign_key :folders, :users,   column: :owner_id
    add_foreign_key :folders, :folders, column: :parent_id
  end
end
