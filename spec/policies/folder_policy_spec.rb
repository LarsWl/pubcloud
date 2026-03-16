require "rails_helper"

RSpec.describe FolderPolicy do
  let(:user) do
    User.create!(email: "user@example.com", password: "password123", password_confirmation: "password123")
  end

  let(:folder) { Folder.new(owner: user, name: "Work") }

  describe "#new? / #create?" do
    it "allows any authenticated user" do
      policy = described_class.new(user, folder)

      expect(policy.new?).to be(true)
      expect(policy.create?).to be(true)
    end

    it "denies unauthenticated" do
      policy = described_class.new(nil, folder)

      expect(policy.new?).to be(false)
      expect(policy.create?).to be(false)
    end
  end
end
