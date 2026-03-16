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

    it "shows New folder button at root and depth-1 and depth-2" do
      level1 = Folder.create!(owner: user, name: "Family")
      level2 = Folder.create!(owner: user, name: "Photos", parent: level1)
      sign_in user

      get files_path
      expect(response.body).to include("New folder")

      get files_path(folder_id: level1.id)
      expect(response.body).to include("New folder")

      get files_path(folder_id: level2.id)
      expect(response.body).to include("New folder")
    end

    it "hides New folder button at depth-3" do
      level1 = Folder.create!(owner: user, name: "Family")
      level2 = Folder.create!(owner: user, name: "Photos", parent: level1)
      level3 = Folder.create!(owner: user, name: "2024",   parent: level2)
      sign_in user

      get files_path(folder_id: level3.id)

      expect(response.body).not_to include("New folder")
    end
  end

  describe "folder tree rendering" do
    it "renders tree items as links without browser-default styling classes" do
      Folder.create!(owner: user, name: "Documents")

      sign_in user
      get files_path

      expect(response.body).to include('class="files-tree-item depth-0"')
    end

    it "applies is-active class to the current folder tree item" do
      folder = Folder.create!(owner: user, name: "Photos")

      sign_in user
      get files_path(folder_id: folder.id)

      expect(response.body).to include("files-tree-item depth-0 is-active")
    end

    it "applies depth-1 class to child folder tree items when parent is active" do
      parent = Folder.create!(owner: user, name: "Family")
      child  = Folder.create!(owner: user, name: "Photos", parent: parent)

      sign_in user
      get files_path(folder_id: parent.id)

      expect(response.body).to include("files-tree-item depth-1")
      expect(response.body).to include(child.name)
    end

    it "applies depth-2 class to grandchild folder tree items when grandchild is active" do
      root        = Folder.create!(owner: user, name: "Family")
      child       = Folder.create!(owner: user, name: "Photos", parent: root)
      grandchild  = Folder.create!(owner: user, name: "2024", parent: child)

      sign_in user
      get files_path(folder_id: grandchild.id)

      expect(response.body).to include("files-tree-item depth-2")
      expect(response.body).to include(grandchild.name)
    end

    it "shows depth-2 items when navigating into a depth-1 folder that has children" do
      root        = Folder.create!(owner: user, name: "Family")
      child       = Folder.create!(owner: user, name: "Photos", parent: root)
      grandchild  = Folder.create!(owner: user, name: "2024", parent: child)

      sign_in user
      get files_path(folder_id: child.id)

      expect(response.body).to include("files-tree-item depth-2")
      expect(response.body).to include(grandchild.name)
    end

    it "wires the sidebar tree with folder-tree Stimulus controller" do
      sign_in user
      get files_path

      expect(response.body).to include('data-controller="folder-tree"')
    end

    it "wires tree list items with folder-tree hover actions" do
      Folder.create!(owner: user, name: "Work")

      sign_in user
      get files_path

      expect(response.body).to include('data-action="mouseenter->folder-tree#hoverOn mouseleave->folder-tree#hoverOff"')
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

  describe "GET /files/:id/download" do
    let(:stored_file) { StoredFile.create!(owner: user, name: "report.pdf") }

    before do
      stored_file.file.attach(
        io: StringIO.new("pdf content"),
        filename: "report.pdf",
        content_type: "application/pdf"
      )
    end

    it "redirects unauthenticated user to sign in" do
      get download_file_path(stored_file)

      expect(response).to redirect_to(new_user_session_path)
    end

    it "allows owner to download" do
      sign_in user

      get download_file_path(stored_file)

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("application/pdf")
      expect(response.headers["Content-Disposition"]).to include("attachment")
      expect(response.headers["Content-Disposition"]).to include("report.pdf")
    end

    it "allows user with active grant to download" do
      grant_user = User.create!(
        email: "granted@example.com",
        password: "password123",
        password_confirmation: "password123"
      )
      FileGrant.create!(stored_file: stored_file, user: grant_user, role: :viewer)
      sign_in grant_user

      get download_file_path(stored_file)

      expect(response).to have_http_status(:ok)
    end

    it "denies user with no grant and redirects with alert" do
      sign_in other

      get download_file_path(stored_file)

      expect(response).to redirect_to(files_path)
      expect(flash[:alert]).to be_present
    end

    it "redirects with alert when file has no attachment" do
      empty_file = StoredFile.create!(owner: user, name: "empty.txt")
      sign_in user

      get download_file_path(empty_file)

      expect(response).to redirect_to(files_path)
      expect(flash[:alert]).to be_present
    end

    it "returns 404 for non-existent id" do
      sign_in user

      get download_file_path(999_999)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /files/new" do
    it "redirects unauthenticated user to sign in" do
      get new_file_path

      expect(response).to redirect_to(new_user_session_path)
    end

    it "renders upload form" do
      sign_in user

      get new_file_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Upload a file")
    end

    it "threads folder_id into the form" do
      folder = Folder.create!(owner: user, name: "Docs")
      sign_in user

      get new_file_path(folder_id: folder.id)

      expect(response.body).to include(folder.id.to_s)
    end
  end

  describe "POST /files" do
    let(:upload) do
      Rack::Test::UploadedFile.new(
        StringIO.new("hello"),
        "text/plain",
        original_filename: "hello.txt"
      )
    end

    it "redirects unauthenticated user to sign in" do
      post files_path, params: { stored_file: { file: upload } }

      expect(response).to redirect_to(new_user_session_path)
    end

    it "creates StoredFile with attachment and redirects" do
      sign_in user

      expect {
        post files_path, params: { stored_file: { file: upload, folder_id: "" } }
      }.to change(StoredFile, :count).by(1)

      expect(response).to redirect_to(files_path(folder_id: nil))
      expect(flash[:notice]).to eq("File uploaded.")
      f = StoredFile.last
      expect(f.owner).to eq(user)
      expect(f.name).to eq("hello.txt")
      expect(f.file.attached?).to be(true)
    end

    it "uploads into correct folder" do
      folder = Folder.create!(owner: user, name: "Docs")
      sign_in user

      post files_path, params: { stored_file: { file: upload, folder_id: folder.id } }

      expect(response).to redirect_to(files_path(folder_id: folder.id.to_s))
      expect(StoredFile.last.folder).to eq(folder)
    end

    it "re-renders form with 422 when no file provided" do
      sign_in user

      post files_path, params: { stored_file: { file: nil, folder_id: "" } }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(response.body).to include("Upload a file")
    end
  end
end
