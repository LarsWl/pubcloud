class StoredFilePolicy < ApplicationPolicy
  def show?
    return false unless user
    return false unless record.active?

    owner? || record.file_grants.active.exists?(user_id: user.id)
  end

  def download?
    show?
  end

  def create?
    user.present?
  end

  def update?
    return false unless user
    return false unless record.active?

    owner? || record.file_grants.active.editor.exists?(user_id: user.id)
  end

  def destroy?
    owner? && record.active?
  end

  def restore?
    owner? && record.deleted?
  end

  class Scope < Scope
    def resolve
      scope.accessible_by(user)
    end
  end

  private

  def owner?
    user.present? && record.owner_id == user.id
  end
end
