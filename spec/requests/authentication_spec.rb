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
end
