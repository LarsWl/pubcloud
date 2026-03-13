class CreateStoredFiles < ActiveRecord::Migration[8.1]
  def change
    create_table :stored_files do |t|
      t.references :owner, null: false, foreign_key: { to_table: :users }
      t.string :name, null: false
      t.datetime :deleted_at

      t.timestamps
    end

    add_index :stored_files, :deleted_at
    add_index :stored_files, [ :owner_id, :created_at ]
  end
end
