require "rails_helper"

RSpec.describe Invitations::Issue, type: :service do
  let(:admin) do
    User.create!(email: "admin@example.com", password: "password123", password_confirmation: "password123", global_role: :admin)
  end

  it "creates invitation and audit event" do
    result = described_class.call(invited_by: admin, email: " new-user@example.com ", global_role: :user)

    expect(result.token).to be_present
    expect(result.invitation.email).to eq("new-user@example.com")
    expect(result.invitation.token_digest).to eq(Invitation.digest_token(result.token))
    expect(AuditEvent.where(action: "invitation.created").count).to eq(1)
  end
end
