require "digest"
require "securerandom"

module Invitations
  class Issue
    Result = Data.define(:invitation, :token)

    def self.call(invited_by:, email:, global_role: :user, expires_in: 24.hours)
      token = SecureRandom.urlsafe_base64(32)
      invitation = Invitation.create!(
        invited_by: invited_by,
        email: normalize_email(email),
        token_digest: Invitation.digest_token(token),
        global_role: global_role,
        expires_at: Time.current + expires_in
      )

      AuditEvent.create!(
        actor: invited_by,
        auditable: invitation,
        action: "invitation.created",
        metadata: {
          email: invitation.email,
          global_role: invitation.global_role,
          expires_at: invitation.expires_at.iso8601
        }
      )

      Result.new(invitation: invitation, token: token)
    end

    def self.normalize_email(email)
      email.to_s.strip.downcase
    end
    private_class_method :normalize_email
  end
end
