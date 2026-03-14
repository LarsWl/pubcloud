require "rails_helper"

RSpec.describe StoredFile, type: :model do
  let(:owner) do
    User.create!(email: "owner@example.com", password: "password123", password_confirmation: "password123")
  end

  let(:viewer) do
    User.create!(email: "viewer@example.com", password: "password123", password_confirmation: "password123")
  end

  let(:outsider) do
    User.create!(email: "outsider@example.com", password: "password123", password_confirmation: "password123")
  end

  describe "validations" do
    it "requires a name" do
      stored_file = described_class.new(owner: owner)

      expect(stored_file).not_to be_valid
      expect(stored_file.errors[:name]).to include("can't be blank")
    end

    it "rejects attachments larger than 200 GB" do
      stored_file = described_class.new(owner: owner, name: "movie.mkv")
      stored_file.file.attach(io: StringIO.new("small payload"), filename: "movie.mkv", content_type: "video/x-matroska")
      allow(stored_file.file.blob).to receive(:byte_size).and_return(described_class::MAX_UPLOAD_SIZE + 1)

      expect(stored_file).not_to be_valid
      expect(stored_file.errors[:file]).to include("must be 200 GB or smaller")
    end
  end

  describe ".accessible_by" do
    it "returns active files owned by user or explicitly granted" do
      owned = described_class.create!(owner: owner, name: "owned.pdf")
      granted = described_class.create!(owner: outsider, name: "shared.pdf")
      expiring = described_class.create!(owner: outsider, name: "expiring.pdf")
      deleted = described_class.create!(owner: owner, name: "deleted.pdf", deleted_at: Time.current)
      hidden = described_class.create!(owner: outsider, name: "hidden.pdf")

      FileGrant.create!(stored_file: granted, user: owner, role: :viewer)
      expired_grant = FileGrant.create!(stored_file: expiring, user: owner, role: :viewer, expires_at: 1.hour.from_now)
      expired_grant.update_column(:expires_at, 1.minute.ago)

      expect(described_class.accessible_by(owner)).to contain_exactly(owned, granted)
      expect(described_class.accessible_by(nil)).to be_empty
      expect(described_class.accessible_by(viewer)).to be_empty
      expect(described_class.accessible_by(owner)).not_to include(deleted, hidden, expiring)
    end
  end

  describe "soft delete" do
    it "supports soft delete and restore with retention timestamp" do
      stored_file = described_class.create!(owner: owner, name: "family.zip")
      deleted_at = Time.zone.parse("2026-03-13 10:00:00")

      stored_file.soft_delete!(at: deleted_at)

      expect(stored_file).to be_deleted
      expect(stored_file.purge_scheduled_at).to eq(deleted_at + described_class::RECOVERY_WINDOW)

      stored_file.restore!

      expect(stored_file).not_to be_deleted
      expect(stored_file.purge_scheduled_at).to be_nil
    end
  end

  describe "folder association" do
    let(:folder) { Folder.create!(owner: owner, name: "Docs") }

    it "belongs to folder optionally" do
      file_in_folder = described_class.create!(owner: owner, name: "doc.txt", folder: folder)
      file_at_root   = described_class.create!(owner: owner, name: "root.txt")

      expect(file_in_folder.folder).to eq(folder)
      expect(file_at_root.folder).to be_nil
    end

    it ".in_folder returns files in the given folder" do
      in_folder = described_class.create!(owner: owner, name: "in.txt", folder: folder)
      at_root   = described_class.create!(owner: owner, name: "root.txt")

      expect(described_class.in_folder(folder.id)).to include(in_folder)
      expect(described_class.in_folder(folder.id)).not_to include(at_root)
      expect(described_class.in_folder(nil)).to include(at_root)
      expect(described_class.in_folder(nil)).not_to include(in_folder)
    end
  end

  describe "access checks" do
    it "allows owner and granted users to view" do
      stored_file = described_class.create!(owner: owner, name: "doc.txt")
      FileGrant.create!(stored_file: stored_file, user: viewer, role: :viewer)

      expect(stored_file.can_view?(owner)).to be(true)
      expect(stored_file.can_view?(viewer)).to be(true)
      expect(stored_file.can_view?(outsider)).to be(false)
    end

    it "allows edits for owner and editor grants only" do
      stored_file = described_class.create!(owner: owner, name: "doc.txt")
      FileGrant.create!(stored_file: stored_file, user: viewer, role: :viewer)

      expect(stored_file.can_edit?(owner)).to be(true)
      expect(stored_file.can_edit?(viewer)).to be(false)

      stored_file.file_grants.find_by!(user: viewer).update!(role: :editor)

      expect(stored_file.can_edit?(viewer)).to be(true)
      expect(stored_file.can_edit?(outsider)).to be(false)
    end

    it "does not allow view or edit with expired grant" do
      stored_file = described_class.create!(owner: owner, name: "doc.txt")
      grant = FileGrant.create!(stored_file: stored_file, user: viewer, role: :editor, expires_at: 1.hour.from_now)
      grant.update_column(:expires_at, 1.minute.ago)

      expect(stored_file.can_view?(viewer)).to be(false)
      expect(stored_file.can_edit?(viewer)).to be(false)
    end

    it "does not allow view or edit after soft delete" do
      stored_file = described_class.create!(owner: owner, name: "archived.txt", deleted_at: Time.current)
      FileGrant.create!(stored_file: stored_file, user: viewer, role: :editor)

      expect(stored_file.can_view?(owner)).to be(false)
      expect(stored_file.can_view?(viewer)).to be(false)
      expect(stored_file.can_edit?(owner)).to be(false)
      expect(stored_file.can_edit?(viewer)).to be(false)
    end
  end
end
