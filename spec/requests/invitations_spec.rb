require "rails_helper"

RSpec.describe "Invitations", type: :request do
  let(:admin) do
    User.create!(email: "admin@example.com", password: "password123", password_confirmation: "password123", global_role: :admin)
  end

  it "allows invited user to create account from token" do
    issued = Invitations::Issue.call(invited_by: admin, email: "member@example.com")

    expect do
      post complete_invitation_path(token: issued.token), params: {
        invitation: {
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end.to change(User, :count).by(1)

    expect(response).to redirect_to(root_path)
    follow_redirect!
    expect(response.body).to include("Signed in as")
  end

  it "returns not found for invalid token page" do
    get accept_invitation_path(token: "invalid-token")

    expect(response).to have_http_status(:not_found)
  end
end
