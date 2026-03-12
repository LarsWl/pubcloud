class CreateAuditEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :audit_events do |t|
      t.string :action, null: false
      t.jsonb :metadata, null: false, default: {}
      t.references :actor, null: true, foreign_key: { to_table: :users }
      t.references :auditable, polymorphic: true, null: true

      t.timestamps
    end

    add_index :audit_events, :action
  end
end
