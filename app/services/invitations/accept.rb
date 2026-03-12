require "digest"

module Invitations
  class Accept
    Result = Data.define(:success?, :user, :invitation, :errors)

    def self.call(token:, password:, password_confirmation:)
      invitation = Invitation.find_by(token_digest: Invitation.digest_token(token.to_s))
      return Result.new(success?: false, user: nil, invitation: nil, errors: [ "Invitation not found" ]) if invitation.nil?
      return Result.new(success?: false, user: nil, invitation: invitation, errors: [ "Invitation is no longer active" ]) unless invitation.active?

      user = nil

      Invitation.transaction do
        user = User.new(
          email: invitation.email,
          password: password,
          password_confirmation: password_confirmation,
          global_role: invitation.global_role
        )
        user.save!

        invitation.update!(accepted_at: Time.current)

        AuditEvent.create!(
          actor: user,
          auditable: invitation,
          action: "invitation.accepted",
          metadata: { email: user.email, global_role: user.global_role }
        )
      end

      Result.new(success?: true, user: user, invitation: invitation, errors: [])
    rescue ActiveRecord::RecordInvalid => e
      errors = e.record.errors.full_messages.presence || [ "Unable to accept invitation" ]
      Result.new(success?: false, user: user, invitation: invitation, errors: errors)
    end
  end
end
