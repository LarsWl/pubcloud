require "rails_helper"

RSpec.describe Invitation, type: :model do
  let(:admin) do
    User.create!(email: "admin@example.com", password: "password123", password_confirmation: "password123", global_role: :admin)
  end

  describe ".active" do
    it "returns only not accepted and not expired invites" do
      active = described_class.create!(
        email: "active@example.com",
        token_digest: "active",
        expires_at: 24.hours.from_now,
        global_role: :user,
        invited_by: admin
      )
      described_class.create!(
        email: "expired@example.com",
        token_digest: "expired",
        expires_at: 1.hour.ago,
        global_role: :user,
        invited_by: admin
      )
      described_class.create!(
        email: "accepted@example.com",
        token_digest: "accepted",
        expires_at: 24.hours.from_now,
        accepted_at: Time.current,
        global_role: :user,
        invited_by: admin
      )

      expect(described_class.active).to contain_exactly(active)
    end
  end

  describe "#active?" do
    it "is false for accepted invitation" do
      invitation = described_class.create!(
        email: "accepted@example.com",
        token_digest: "accepted-token",
        expires_at: 24.hours.from_now,
        accepted_at: Time.current,
        global_role: :user,
        invited_by: admin
      )

      expect(invitation).not_to be_active
    end
  end
end
