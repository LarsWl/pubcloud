require "rails_helper"

RSpec.describe "Files", type: :request do
  let(:user) do
    User.create!(email: "member@example.com", password: "password123", password_confirmation: "password123")
  end

  let(:other) do
    User.create!(email: "other@example.com", password: "password123", password_confirmation: "password123")
  end

  it "redirects unauthenticated user to sign in" do
    get files_path

    expect(response).to redirect_to(new_user_session_path)
  end

  describe "root view (no folder_id)" do
    it "renders the files page with Home breadcrumb" do
      sign_in user

      get files_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("PubCloud")
      expect(response.body).to include("Home")
      expect(response.body).to include("Upload")
      expect(response.body).to include("Signed in as")
    end

    it "shows only root files belonging to the user" do
      owned = StoredFile.create!(owner: user, name: "my-doc.txt")
      _other_file = StoredFile.create!(owner: other, name: "their-doc.txt")

      sign_in user

      get files_path

      expect(response.body).to include("my-doc.txt")
      expect(response.body).not_to include("their-doc.txt")
    end

    it "does not show a file inside a folder in the root view" do
      folder = Folder.create!(owner: user, name: "Photos")
      _nested = StoredFile.create!(owner: user, name: "nested.jpg", folder: folder)

      sign_in user

      get files_path

      expect(response.body).not_to include("nested.jpg")
    end
  end

  describe "folder navigation" do
    it "shows folder contents and correct breadcrumbs" do
      folder  = Folder.create!(owner: user, name: "Photos")
      inside  = StoredFile.create!(owner: user, name: "pic.jpg", folder: folder)
      outside = StoredFile.create!(owner: user, name: "root-doc.txt")

      sign_in user

      get files_path(folder_id: folder.id)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Home / Photos")
      expect(response.body).to include(inside.name)
      expect(response.body).not_to include(outside.name)
    end

    it "builds nested breadcrumbs for a child folder" do
      parent = Folder.create!(owner: user, name: "Family")
      child  = Folder.create!(owner: user, name: "Photos", parent: parent)

      sign_in user

      get files_path(folder_id: child.id)

      expect(response.body).to include("Home / Family / Photos")
    end
  end

  describe "forbidden folder" do
    it "renders access denied when folder_id belongs to another user" do
      other_folder = Folder.create!(owner: other, name: "Private")

      sign_in user

      get files_path(folder_id: other_folder.id)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Access denied")
      expect(response.body).to include("Request access")
    end

    it "renders access denied for a non-existent folder_id" do
      sign_in user

      get files_path(folder_id: 999_999)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Access denied")
    end
  end
end
