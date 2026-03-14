class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable,
         :recoverable, :rememberable, :validatable

  enum :global_role, { user: 0, admin: 1 }, default: :user

  has_many :issued_invitations, class_name: "Invitation", foreign_key: :invited_by_id, inverse_of: :invited_by, dependent: :restrict_with_exception
  has_many :audit_events, foreign_key: :actor_id, inverse_of: :actor, dependent: :nullify
  has_many :owned_files, class_name: "StoredFile", foreign_key: :owner_id, inverse_of: :owner, dependent: :restrict_with_exception
  has_many :folders, foreign_key: :owner_id, inverse_of: :owner
  has_many :file_grants, dependent: :destroy, inverse_of: :user
  has_many :granted_files, through: :file_grants, source: :stored_file
end
