class Invitation < ApplicationRecord
  belongs_to :invited_by, class_name: "User", inverse_of: :issued_invitations
  has_many :audit_events, as: :auditable, dependent: :nullify

  enum :global_role, { user: 0, admin: 1 }, default: :user

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :token_digest, presence: true, uniqueness: true
  validates :expires_at, presence: true

  scope :active, -> { where(accepted_at: nil).where("expires_at > ?", Time.current) }

  def accepted?
    accepted_at.present?
  end

  def expired?
    expires_at <= Time.current
  end

  def active?
    !accepted? && !expired?
  end

  def self.digest_token(token)
    Digest::SHA256.hexdigest(token)
  end
end
