class FilesController < ApplicationController
  before_action :authenticate_user!

  def index
    resolve_current_folder
    return if @forbidden_state

    @cards             = build_cards(@current_folder)
    @breadcrumbs       = build_breadcrumbs(@current_folder)
    @folder_tree       = build_folder_tree(@current_folder)
    @selected_card_ids = []
    @selected_state    = false
    @details_card      = nil
  end

  def new
    @stored_file      = StoredFile.new(folder_id: params[:folder_id])
    @current_folder_id = params[:folder_id]
    authorize @stored_file, :create?
  end

  def create
    @stored_file = StoredFile.new(owner: current_user, folder_id: file_params[:folder_id])
    authorize @stored_file, :create?

    if file_params[:file].blank?
      @stored_file.errors.add(:file, "must be provided")
      @current_folder_id = file_params[:folder_id]
      render :new, status: :unprocessable_entity
      return
    end

    @stored_file.name = file_params[:file].original_filename
    @stored_file.file.attach(file_params[:file])

    if @stored_file.save
      redirect_to files_path(folder_id: file_params[:folder_id].presence), notice: "File uploaded."
    else
      @current_folder_id = file_params[:folder_id]
      render :new, status: :unprocessable_entity
    end
  end

  def download
    stored_file = StoredFile.find(params[:id])
    authorize stored_file, :download?

    unless stored_file.file.attached?
      redirect_to files_path, alert: "This file has no attachment."
      return
    end

    send_data stored_file.file.download,
              filename: stored_file.name,
              content_type: stored_file.file.content_type,
              disposition: "attachment"
  end

  private

  def resolve_current_folder
    @current_folder = nil
    return if params[:folder_id].blank?

    @current_folder = Folder.active.owned_by(current_user).find_by(id: params[:folder_id])
    if @current_folder.nil?
      @forbidden_state   = true
      @breadcrumbs       = [ "Home" ]
      @folder_tree       = build_folder_tree(nil)
      @cards             = []
      @selected_card_ids = []
      @selected_state    = false
      @details_card      = nil
    end
  end

  def build_cards(folder)
    StoredFile
      .accessible_by(current_user)
      .in_folder(folder&.id)
      .with_attached_file
      .order(:name)
      .map { |f| StoredFileCard.new(f).to_h }
  end

  def build_breadcrumbs(folder)
    return [ "Home" ] if folder.nil?

    path, current = [], folder
    while current
      path.unshift(current.name)
      current = current.parent
    end
    [ "Home" ] + path
  end

  def build_folder_tree(current_folder)
    active_path_ids = ancestor_ids(current_folder)
    root_folders    = Folder.active.owned_by(current_user).at_root.order(:name)
    home_node       = { label: "Home", depth: 0, active: current_folder.nil?, id: nil }

    folder_nodes = root_folders.flat_map do |root|
      is_root_active = current_folder&.id == root.id
      nodes          = [ { label: root.name, depth: 0, active: is_root_active, id: root.id } ]

      if is_root_active || active_path_ids.include?(root.id)
        children = Folder.active.owned_by(current_user).in_folder(root.id).order(:name)
        nodes += children.flat_map do |child|
          is_child_active = current_folder&.id == child.id
          child_nodes     = [ { label: child.name, depth: 1, active: is_child_active, id: child.id } ]

          if is_child_active || active_path_ids.include?(child.id)
            grandchildren = Folder.active.owned_by(current_user).in_folder(child.id).order(:name)
            child_nodes += grandchildren.map do |grandchild|
              { label: grandchild.name, depth: 2, active: current_folder&.id == grandchild.id, id: grandchild.id }
            end
          end

          child_nodes
        end
      end
      nodes
    end

    [ home_node ] + folder_nodes
  end

  def file_params
    params.require(:stored_file).permit(:file, :folder_id)
  end

  def ancestor_ids(folder)
    return [] if folder.nil?

    ids, current = [], folder.parent
    while current
      ids << current.id
      current = current.parent
    end
    ids
  end
end
