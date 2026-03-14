class Folder < ApplicationRecord
  belongs_to :owner, class_name: "User", inverse_of: :folders
  belongs_to :parent, class_name: "Folder", optional: true, inverse_of: :subfolders
  has_many   :subfolders, class_name: "Folder", foreign_key: :parent_id,
             inverse_of: :parent, dependent: :destroy
  has_many   :stored_files, dependent: :nullify

  validates :name, presence: true, length: { maximum: 255 }

  scope :active,    -> { where(deleted_at: nil) }
  scope :at_root,   -> { where(parent_id: nil) }
  scope :in_folder, ->(id) { where(parent_id: id) }
  scope :owned_by,  ->(user) { where(owner_id: user.id) }

  def deleted?     = deleted_at.present?
  def active?      = !deleted?
  def owner?(user) = user.present? && owner_id == user.id
end
