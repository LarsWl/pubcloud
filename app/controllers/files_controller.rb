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
      is_active = current_folder&.id == root.id
      nodes     = [ { label: root.name, depth: 0, active: is_active, id: root.id } ]

      if is_active || active_path_ids.include?(root.id)
        children = Folder.active.owned_by(current_user).in_folder(root.id).order(:name)
        nodes += children.map do |child|
          { label: child.name, depth: 1, active: current_folder&.id == child.id, id: child.id }
        end
      end
      nodes
    end

    [ home_node ] + folder_nodes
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
