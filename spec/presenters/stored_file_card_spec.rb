require "rails_helper"

RSpec.describe StoredFileCard do
  let(:owner) do
    User.create!(email: "owner@example.com", password: "password123", password_confirmation: "password123")
  end

  describe "#to_h" do
    it "returns correct keys for a file with attachment" do
      sf = StoredFile.create!(owner: owner, name: "photo.jpg")
      sf.file.attach(io: StringIO.new("data"), filename: "photo.jpg", content_type: "image/jpeg")

      result = described_class.new(sf).to_h

      expect(result[:id]).to eq(sf.id.to_s)
      expect(result[:name]).to eq("photo.jpg")
      expect(result[:kind]).to eq(:file)
      expect(result[:content_type]).to eq("image/jpeg")
      expect(result[:modified_on]).to match(/\A\d{4}-\d{2}-\d{2}\z/)
    end

    it "formats byte size as MB" do
      sf = StoredFile.create!(owner: owner, name: "photo.jpg")
      sf.file.attach(io: StringIO.new("x"), filename: "photo.jpg", content_type: "image/jpeg")
      allow(sf.file.blob).to receive(:byte_size).and_return(2_400_000)

      result = described_class.new(sf).to_h

      expect(result[:meta]).to eq("2.4 MB")
    end

    it "returns '—' for a file without attachment" do
      sf = StoredFile.create!(owner: owner, name: "orphan.txt")

      result = described_class.new(sf).to_h

      expect(result[:meta]).to eq("—")
      expect(result[:content_type]).to be_nil
    end

    it "returns :file as kind symbol" do
      sf = StoredFile.create!(owner: owner, name: "doc.txt")

      expect(described_class.new(sf).to_h[:kind]).to be_a(Symbol).and eq(:file)
    end
  end
end
