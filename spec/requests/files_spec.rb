require "rails_helper"

RSpec.describe "Files", type: :request do
  let(:user) do
    User.create!(email: "member@example.com", password: "password123", password_confirmation: "password123")
  end

  it "redirects unauthenticated user to sign in" do
    get files_path

    expect(response).to redirect_to(new_user_session_path)
  end

  it "renders files list mockup for authenticated user" do
    sign_in user

    get files_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("PubCloud")
    expect(response.body).to include("Home / Family / Photos")
    expect(response.body).to include("Trip-Italy")
    expect(response.body).to include("Upload")
    expect(response.body).to include("Signed in as")
  end

  it "renders selected state mockup" do
    sign_in user

    get files_path(state: "selected")

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("2 items selected")
    expect(response.body).to include("Details")
  end

  it "renders forbidden state mockup" do
    sign_in user

    get files_path(state: "forbidden")

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Access denied")
    expect(response.body).to include("Request access")
  end
end
