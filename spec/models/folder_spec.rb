require "rails_helper"

RSpec.describe Folder, type: :model do
  let(:owner) do
    User.create!(email: "owner@example.com", password: "password123", password_confirmation: "password123")
  end

  let(:other) do
    User.create!(email: "other@example.com", password: "password123", password_confirmation: "password123")
  end

  describe "validations" do
    it "requires a name" do
      folder = described_class.new(owner: owner)

      expect(folder).not_to be_valid
      expect(folder.errors[:name]).to include("can't be blank")
    end

    it "rejects names longer than 255 characters" do
      folder = described_class.new(owner: owner, name: "a" * 256)

      expect(folder).not_to be_valid
      expect(folder.errors[:name]).to be_present
    end

    it "accepts a valid name" do
      folder = described_class.new(owner: owner, name: "Photos")

      expect(folder).to be_valid
    end
  end

  describe "associations" do
    it "belongs to owner" do
      folder = described_class.create!(owner: owner, name: "Photos")

      expect(folder.owner).to eq(owner)
    end

    it "supports parent and subfolders" do
      parent = described_class.create!(owner: owner, name: "Family")
      child  = described_class.create!(owner: owner, name: "Photos", parent: parent)

      expect(child.parent).to eq(parent)
      expect(parent.subfolders).to include(child)
    end

    it "allows a root folder with no parent" do
      folder = described_class.create!(owner: owner, name: "Archive")

      expect(folder.parent).to be_nil
    end
  end

  describe "scopes" do
    let!(:root_active)  { described_class.create!(owner: owner, name: "Root") }
    let!(:root_deleted) { described_class.create!(owner: owner, name: "OldRoot", deleted_at: Time.current) }
    let!(:child)        { described_class.create!(owner: owner, name: "Child", parent: root_active) }
    let!(:other_root)   { described_class.create!(owner: other, name: "OtherRoot") }

    it ".active returns non-deleted folders" do
      expect(described_class.active).to include(root_active, child)
      expect(described_class.active).not_to include(root_deleted)
    end

    it ".at_root returns folders without a parent" do
      expect(described_class.at_root).to include(root_active, root_deleted, other_root)
      expect(described_class.at_root).not_to include(child)
    end

    it ".in_folder returns folders with the given parent_id" do
      expect(described_class.in_folder(root_active.id)).to include(child)
      expect(described_class.in_folder(root_active.id)).not_to include(root_active, other_root)
    end

    it ".owned_by returns only folders for the given user" do
      expect(described_class.owned_by(owner)).to include(root_active, root_deleted, child)
      expect(described_class.owned_by(owner)).not_to include(other_root)
    end
  end

  describe "#owner?" do
    let(:folder) { described_class.create!(owner: owner, name: "Photos") }

    it "returns true for the owner" do
      expect(folder.owner?(owner)).to be(true)
    end

    it "returns false for another user" do
      expect(folder.owner?(other)).to be(false)
    end

    it "returns false for nil" do
      expect(folder.owner?(nil)).to be(false)
    end
  end

  describe "#deleted? / #active?" do
    it "reflects deleted_at state" do
      folder = described_class.create!(owner: owner, name: "Old")

      expect(folder).to be_active
      expect(folder).not_to be_deleted

      folder.update!(deleted_at: Time.current)

      expect(folder).to be_deleted
      expect(folder).not_to be_active
    end
  end
end
