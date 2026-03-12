require "rails_helper"

RSpec.describe Invitations::Accept, type: :service do
  let(:admin) do
    User.create!(email: "admin@example.com", password: "password123", password_confirmation: "password123", global_role: :admin)
  end

  it "creates a user and marks invitation accepted" do
    issued = Invitations::Issue.call(invited_by: admin, email: "member@example.com")

    result = described_class.call(
      token: issued.token,
      password: "password123",
      password_confirmation: "password123"
    )

    expect(result).to be_success
    expect(result.user).to be_persisted
    expect(result.invitation.reload.accepted_at).to be_present
    expect(AuditEvent.where(action: "invitation.accepted").count).to eq(1)
  end

  it "fails for expired invitation" do
    issued = Invitations::Issue.call(invited_by: admin, email: "member@example.com", expires_in: -1.hour)

    result = described_class.call(
      token: issued.token,
      password: "password123",
      password_confirmation: "password123"
    )

    expect(result).not_to be_success
    expect(result.errors).to include("Invitation is no longer active")
  end
end
