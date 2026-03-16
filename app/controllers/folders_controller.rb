class FoldersController < ApplicationController
  before_action :authenticate_user!

  def new
    @folder            = Folder.new(parent_id: params[:parent_id])
    @current_folder_id = params[:parent_id]
    authorize @folder, :new?
  end

  def create
    parent = resolve_parent(folder_params[:parent_id])
    return if performed?

    @folder = Folder.new(name: folder_params[:name], owner: current_user, parent: parent)
    authorize @folder, :create?

    if @folder.save
      redirect_to files_path(folder_id: @folder.id), notice: "Folder created."
    else
      @current_folder_id = folder_params[:parent_id]
      render :new, status: :unprocessable_entity
    end
  end

  private

  def resolve_parent(parent_id)
    return nil if parent_id.blank?

    parent = Folder.active.owned_by(current_user).find_by(id: parent_id)
    unless parent
      redirect_to files_path, alert: "Folder not found."
      return nil
    end

    if parent.parent&.parent.present?
      redirect_to files_path(folder_id: parent_id), alert: "Folders cannot be nested more than 3 levels deep."
      return nil
    end

    parent
  end

  def folder_params
    params.require(:folder).permit(:name, :parent_id)
  end
end
