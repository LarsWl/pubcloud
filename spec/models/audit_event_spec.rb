require "rails_helper"

RSpec.describe AuditEvent, type: :model do
  it "requires action" do
    event = described_class.new

    expect(event).not_to be_valid
    expect(event.errors[:action]).to include("can't be blank")
  end
end
