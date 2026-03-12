module Admin
  class AuditEventsController < BaseController
    def index
      @audit_events = AuditEvent.includes(:actor, :auditable).order(created_at: :desc).limit(200)
    end
  end
end
