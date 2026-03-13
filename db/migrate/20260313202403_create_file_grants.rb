class CreateFileGrants < ActiveRecord::Migration[8.1]
  def change
    create_table :file_grants do |t|
      t.references :stored_file, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :role, null: false, default: 0

      t.timestamps
    end

    add_index :file_grants, [ :stored_file_id, :user_id ], unique: true
    add_index :file_grants, [ :user_id, :role ]
  end
end
