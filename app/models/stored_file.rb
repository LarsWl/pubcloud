class StoredFile < ApplicationRecord
  MAX_UPLOAD_SIZE = 200.gigabytes
  RECOVERY_WINDOW = 30.days

  belongs_to :owner, class_name: "User", inverse_of: :owned_files
  belongs_to :folder, optional: true

  has_one_attached :file

  has_many :file_grants, dependent: :destroy, inverse_of: :stored_file
  has_many :granted_users, through: :file_grants, source: :user

  validates :name, presence: true, length: { maximum: 255 }
  validate :file_size_within_limit

  scope :active,    -> { where(deleted_at: nil) }
  scope :deleted,   -> { where.not(deleted_at: nil) }
  scope :in_folder, ->(id) { where(folder_id: id) }
  scope :accessible_by, lambda { |user|
    return none unless user

    now = Time.current
    active
      .where(
        <<~SQL.squish,
          stored_files.owner_id = :user_id OR EXISTS (
            SELECT 1
            FROM file_grants
            WHERE file_grants.stored_file_id = stored_files.id
              AND file_grants.user_id = :user_id
              AND (file_grants.expires_at IS NULL OR file_grants.expires_at > :now)
          )
        SQL
        user_id: user.id,
        now: now
      )
  }

  def deleted?
    deleted_at.present?
  end

  def active?
    !deleted?
  end

  def soft_delete!(at: Time.current)
    update!(deleted_at: at)
  end

  def restore!
    update!(deleted_at: nil)
  end

  def purge_scheduled_at
    deleted_at&.+(RECOVERY_WINDOW)
  end

  def owner?(user)
    user.present? && owner_id == user.id
  end

  def can_view?(user)
    return false unless user
    return false if deleted?

    owner?(user) || file_grants.active.exists?(user_id: user.id)
  end

  def can_edit?(user)
    return false unless user
    return false if deleted?

    owner?(user) || file_grants.active.editor.exists?(user_id: user.id)
  end

  private

  def file_size_within_limit
    return unless file.attached?
    return unless file.blob.byte_size > MAX_UPLOAD_SIZE

    errors.add(:file, "must be 200 GB or smaller")
  end
end
