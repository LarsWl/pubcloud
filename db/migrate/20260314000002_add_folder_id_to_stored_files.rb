class AddFolderIdToStoredFiles < ActiveRecord::Migration[8.1]
  def change
    add_column  :stored_files, :folder_id, :bigint, null: true
    add_index   :stored_files, [ :folder_id, :deleted_at ]
    add_foreign_key :stored_files, :folders
  end
end
