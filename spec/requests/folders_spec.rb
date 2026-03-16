require "rails_helper"

RSpec.describe "Folders", type: :request do
  let(:user) do
    User.create!(email: "user@example.com", password: "password123", password_confirmation: "password123")
  end

  let(:other) do
    User.create!(email: "other@example.com", password: "password123", password_confirmation: "password123")
  end

  describe "GET /folders/new" do
    it "redirects unauthenticated user to sign in" do
      get new_folder_path

      expect(response).to redirect_to(new_user_session_path)
    end

    it "renders the new folder form" do
      sign_in user

      get new_folder_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("New folder")
      expect(response.body).to include("Folder name")
    end

    it "threads parent_id into the form when given" do
      parent = Folder.create!(owner: user, name: "Photos")
      sign_in user

      get new_folder_path(parent_id: parent.id)

      expect(response.body).to include(parent.id.to_s)
    end

    it "shows breadcrumb with Files link" do
      sign_in user

      get new_folder_path

      expect(response.body).to include("Files")
      expect(response.body).to include("New folder")
    end
  end

  describe "POST /folders" do
    it "redirects unauthenticated user to sign in" do
      post folders_path, params: { folder: { name: "Work", parent_id: "" } }

      expect(response).to redirect_to(new_user_session_path)
    end

    it "creates a root folder and redirects to its contents" do
      sign_in user

      expect {
        post folders_path, params: { folder: { name: "Documents", parent_id: "" } }
      }.to change(Folder, :count).by(1)

      folder = Folder.last
      expect(folder.name).to eq("Documents")
      expect(folder.owner).to eq(user)
      expect(folder.parent).to be_nil
      expect(response).to redirect_to(files_path(folder_id: folder.id))
      expect(flash[:notice]).to eq("Folder created.")
    end

    it "creates a child folder inside an owned parent" do
      parent = Folder.create!(owner: user, name: "Family")
      sign_in user

      expect {
        post folders_path, params: { folder: { name: "Photos", parent_id: parent.id } }
      }.to change(Folder, :count).by(1)

      folder = Folder.last
      expect(folder.parent).to eq(parent)
      expect(response).to redirect_to(files_path(folder_id: folder.id))
    end

    it "re-renders form with 422 when name is blank" do
      sign_in user

      post folders_path, params: { folder: { name: "", parent_id: "" } }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(response.body).to include("New folder")
      expect(response.body).to include("can&#39;t be blank").or include("can't be blank")
    end

    it "redirects to files index when parent_id belongs to another user" do
      other_folder = Folder.create!(owner: other, name: "Private")
      sign_in user

      post folders_path, params: { folder: { name: "Attempt", parent_id: other_folder.id } }

      expect(response).to redirect_to(files_path)
      expect(flash[:alert]).to be_present
    end

    it "redirects to files index when parent_id does not exist" do
      sign_in user

      post folders_path, params: { folder: { name: "Ghost", parent_id: 999_999 } }

      expect(response).to redirect_to(files_path)
      expect(flash[:alert]).to be_present
    end

    it "rejects creating a 4th-level folder and redirects with alert" do
      level1 = Folder.create!(owner: user, name: "Family")
      level2 = Folder.create!(owner: user, name: "Photos", parent: level1)
      level3 = Folder.create!(owner: user, name: "2024",   parent: level2)
      sign_in user

      expect {
        post folders_path, params: { folder: { name: "January", parent_id: level3.id } }
      }.not_to change(Folder, :count)

      expect(response).to redirect_to(files_path(folder_id: level3.id))
      expect(flash[:alert]).to match(/3 levels/i)
    end

    it "does not assign owner from params" do
      sign_in user

      post folders_path, params: { folder: { name: "Injected", parent_id: "", owner_id: other.id } }

      expect(Folder.last.owner).to eq(user)
    end
  end
end
