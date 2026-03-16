require "rails_helper"

RSpec.describe "Authentication", type: :request do
  it "does not expose self-registration route" do
    get "/users/sign_up"

    expect(response).to have_http_status(:not_found)
  end

  it "redirects unauthenticated root to sign in page" do
    get "/"

    expect(response).to redirect_to(new_user_session_path)
  end

  describe "GET /users/sign_in" do
    it "renders the PubCloud brand" do
      get new_user_session_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("PubCloud")
    end

    it "renders email and password fields" do
      get new_user_session_path
      expect(response.body).to include('type="email"')
      expect(response.body).to include('type="password"')
    end

    it "does not render a sign-up link" do
      get new_user_session_path
      expect(response.body).not_to include("Sign up")
      expect(response.body).not_to include("Create account")
    end

    it "shows the invitation-only footer note" do
      get new_user_session_path
      expect(response.body).to include("Access by invitation only")
    end
  end

  describe "POST /users/sign_in with invalid credentials" do
    it "re-renders the form with a flash alert" do
      post user_session_path, params: {
        user: { email: "wrong@example.com", password: "badpass" }
      }
      expect(response.body).to include("auth-alert")
      expect(response.body).to include("Invalid")
    end
  end
end
