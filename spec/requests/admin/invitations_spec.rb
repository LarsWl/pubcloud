require "rails_helper"

RSpec.describe "Admin::Invitations", type: :request do
  let(:admin) do
    User.create!(email: "admin@example.com", password: "password123", password_confirmation: "password123", global_role: :admin)
  end
  let(:user) do
    User.create!(email: "user@example.com", password: "password123", password_confirmation: "password123", global_role: :user)
  end

  it "blocks regular users from admin invitations page" do
    sign_in user

    get admin_invitations_path

    expect(response).to redirect_to(root_path)
  end

  it "allows admin to create invite" do
    sign_in admin

    expect do
      post admin_invitations_path, params: { invitation: { email: "new@example.com", global_role: "user" } }
    end.to change(Invitation, :count).by(1)
      .and change(AuditEvent, :count).by(1)

    expect(response).to redirect_to(admin_invitations_path)
    expect(flash[:notice]).to include("Invite link:")
  end
end
