class FileGrant < ApplicationRecord
  belongs_to :stored_file, inverse_of: :file_grants
  belongs_to :user, inverse_of: :file_grants

  enum :role, { viewer: 0, editor: 1 }, default: :viewer

  scope :active, -> { where("expires_at IS NULL OR expires_at > ?", Time.current) }
  scope :expired, -> { where.not(expires_at: nil).where("expires_at <= ?", Time.current) }

  validates :user_id, uniqueness: { scope: :stored_file_id }
  validates :role, presence: true
  validates :expires_at, comparison: { greater_than: -> { Time.current } }, allow_nil: true
  validate :user_is_not_owner

  def expired?
    expires_at.present? && expires_at <= Time.current
  end

  def active?
    !expired?
  end

  private

  def user_is_not_owner
    return unless stored_file
    return unless user_id == stored_file.owner_id

    errors.add(:user, "is already the owner")
  end
end
