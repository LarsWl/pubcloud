class AddExpiresAtToFileGrants < ActiveRecord::Migration[8.1]
  def change
    add_column :file_grants, :expires_at, :datetime
    add_index :file_grants, :expires_at
    add_index :file_grants, [ :stored_file_id, :expires_at ]
  end
end
