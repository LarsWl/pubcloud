class AuditEvent < ApplicationRecord
  belongs_to :actor, class_name: "User", optional: true, inverse_of: :audit_events
  belongs_to :auditable, polymorphic: true, optional: true

  validates :action, presence: true
end
