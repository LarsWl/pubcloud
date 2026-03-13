require "rails_helper"

RSpec.describe FileGrant, type: :model do
  let(:owner) do
    User.create!(email: "owner@example.com", password: "password123", password_confirmation: "password123")
  end

  let(:member) do
    User.create!(email: "member@example.com", password: "password123", password_confirmation: "password123")
  end

  let(:stored_file) do
    StoredFile.create!(owner: owner, name: "report.pdf")
  end

  describe "role" do
    it "defaults to viewer" do
      grant = described_class.new(stored_file: stored_file, user: member)

      expect(grant.role).to eq("viewer")
    end

    it "supports editor role" do
      grant = described_class.new(stored_file: stored_file, user: member, role: :editor)

      expect(grant).to be_editor
    end
  end

  describe "validations" do
    it "enforces uniqueness of user per file" do
      described_class.create!(stored_file: stored_file, user: member, role: :viewer)
      duplicate = described_class.new(stored_file: stored_file, user: member, role: :editor)

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:user_id]).to include("has already been taken")
    end

    it "does not allow owner to be added as a grant user" do
      grant = described_class.new(stored_file: stored_file, user: owner, role: :viewer)

      expect(grant).not_to be_valid
      expect(grant.errors[:user]).to include("is already the owner")
    end

    it "does not allow expiration in the past" do
      grant = described_class.new(stored_file: stored_file, user: member, role: :viewer, expires_at: 1.minute.ago)

      expect(grant).not_to be_valid
      expect(grant.errors[:expires_at].join).to include("must be greater than")
    end
  end

  describe "expiration" do
    it "resolves active and expired scopes" do
      no_ttl = described_class.create!(stored_file: stored_file, user: member, role: :viewer)
      future_member = User.create!(email: "future@example.com", password: "password123", password_confirmation: "password123")
      expired_member = User.create!(email: "expired@example.com", password: "password123", password_confirmation: "password123")

      future = described_class.create!(stored_file: stored_file, user: future_member, role: :viewer, expires_at: 2.hours.from_now)
      expired = described_class.create!(stored_file: stored_file, user: expired_member, role: :viewer, expires_at: 2.hours.from_now)
      expired.update_column(:expires_at, 1.minute.ago)

      expect(described_class.active).to contain_exactly(no_ttl, future)
      expect(described_class.expired).to contain_exactly(expired)
      expect(expired).to be_expired
      expect(future).not_to be_expired
    end
  end
end
