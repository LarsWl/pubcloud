require "rails_helper"

RSpec.describe StoredFilePolicy do
  let(:owner) do
    User.create!(email: "owner@example.com", password: "password123", password_confirmation: "password123")
  end

  let(:admin) do
    User.create!(email: "admin@example.com", password: "password123", password_confirmation: "password123", global_role: :admin)
  end

  let(:viewer) do
    User.create!(email: "viewer@example.com", password: "password123", password_confirmation: "password123")
  end

  let(:editor) do
    User.create!(email: "editor@example.com", password: "password123", password_confirmation: "password123")
  end

  let(:stored_file) do
    StoredFile.create!(owner: owner, name: "movie.mkv")
  end

  describe "#show?" do
    it "allows owner" do
      policy = described_class.new(owner, stored_file)

      expect(policy.show?).to be(true)
    end

    it "allows granted viewer" do
      FileGrant.create!(stored_file: stored_file, user: viewer, role: :viewer)
      policy = described_class.new(viewer, stored_file)

      expect(policy.show?).to be(true)
    end

    it "denies expired grant" do
      grant = FileGrant.create!(stored_file: stored_file, user: viewer, role: :viewer, expires_at: 1.hour.from_now)
      grant.update_column(:expires_at, 1.minute.ago)
      policy = described_class.new(viewer, stored_file)

      expect(policy.show?).to be(false)
    end

    it "does not allow admin without explicit grant" do
      policy = described_class.new(admin, stored_file)

      expect(policy.show?).to be(false)
    end

    it "does not allow guest" do
      policy = described_class.new(nil, stored_file)

      expect(policy.show?).to be(false)
    end

    it "does not allow owner for deleted file" do
      stored_file.update!(deleted_at: Time.current)
      policy = described_class.new(owner, stored_file)

      expect(policy.show?).to be(false)
    end
  end

  describe "#update?" do
    it "allows owner" do
      policy = described_class.new(owner, stored_file)

      expect(policy.update?).to be(true)
    end

    it "allows editor and denies viewer" do
      FileGrant.create!(stored_file: stored_file, user: editor, role: :editor)
      FileGrant.create!(stored_file: stored_file, user: viewer, role: :viewer)

      expect(described_class.new(editor, stored_file).update?).to be(true)
      expect(described_class.new(viewer, stored_file).update?).to be(false)
    end

    it "denies expired editor grant" do
      grant = FileGrant.create!(stored_file: stored_file, user: editor, role: :editor, expires_at: 1.hour.from_now)
      grant.update_column(:expires_at, 1.minute.ago)

      expect(described_class.new(editor, stored_file).update?).to be(false)
    end
  end

  describe "#destroy? and #restore?" do
    it "allows owner to destroy active file" do
      policy = described_class.new(owner, stored_file)

      expect(policy.destroy?).to be(true)
      expect(policy.restore?).to be(false)
    end

    it "allows owner to restore deleted file only" do
      stored_file.update!(deleted_at: Time.current)
      policy = described_class.new(owner, stored_file)

      expect(policy.destroy?).to be(false)
      expect(policy.restore?).to be(true)
    end
  end

  describe "#download?" do
    it "allows owner" do
      expect(described_class.new(owner, stored_file).download?).to be(true)
    end

    it "allows viewer with active grant" do
      FileGrant.create!(stored_file: stored_file, user: viewer, role: :viewer)
      expect(described_class.new(viewer, stored_file).download?).to be(true)
    end

    it "denies user with no grant" do
      expect(described_class.new(viewer, stored_file).download?).to be(false)
    end

    it "denies unauthenticated" do
      expect(described_class.new(nil, stored_file).download?).to be(false)
    end

    it "denies access to deleted file" do
      stored_file.update!(deleted_at: Time.current)
      expect(described_class.new(owner, stored_file).download?).to be(false)
    end
  end

  describe "#create?" do
    let(:new_file) { StoredFile.new(owner: owner, name: "new.txt") }

    it "allows any authenticated user" do
      expect(described_class.new(owner, new_file).create?).to be(true)
    end

    it "allows non-owner authenticated user" do
      expect(described_class.new(viewer, new_file).create?).to be(true)
    end

    it "denies unauthenticated" do
      expect(described_class.new(nil, new_file).create?).to be(false)
    end
  end

  describe "scope" do
    it "returns only active accessible files" do
      granted = StoredFile.create!(owner: owner, name: "shared.doc")
      deleted = StoredFile.create!(owner: owner, name: "deleted.doc", deleted_at: Time.current)
      hidden = StoredFile.create!(owner: admin, name: "hidden.doc")
      FileGrant.create!(stored_file: granted, user: viewer, role: :viewer)

      resolved = described_class::Scope.new(viewer, StoredFile.all).resolve

      expect(resolved).to contain_exactly(granted)
      expect(resolved).not_to include(deleted, hidden)
    end
  end
end
