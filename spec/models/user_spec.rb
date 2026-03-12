require "rails_helper"

RSpec.describe User, type: :model do
  describe "global role" do
    it "defaults to user" do
      user = described_class.new(email: "member@example.com", password: "password123", password_confirmation: "password123")

      expect(user.global_role).to eq("user")
    end

    it "supports admin role" do
      admin = described_class.new(email: "admin@example.com", password: "password123", password_confirmation: "password123", global_role: :admin)

      expect(admin).to be_admin
    end
  end
end
