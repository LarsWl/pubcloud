class FilesController < ApplicationController
  before_action :authenticate_user!

  FILE_CARDS = [
    { id: "trip-italy", name: "Trip-Italy", kind: :folder, meta: "Folder" },
    { id: "img-2241", name: "IMG_2241.jpg", kind: :file, meta: "2.4 MB", content_type: "image/jpeg", modified_on: "2026-03-01" },
    { id: "img-2242", name: "IMG_2242.jpg", kind: :file, meta: "2.1 MB", content_type: "image/jpeg", modified_on: "2026-03-01" },
    { id: "img-2243", name: "IMG_2243.jpg", kind: :file, meta: "2.8 MB", content_type: "image/jpeg", modified_on: "2026-03-01" },
    { id: "img-2244", name: "IMG_2244.jpg", kind: :file, meta: "2.3 MB", content_type: "image/jpeg", modified_on: "2026-03-01" },
    { id: "family-2025", name: "Family-2025", kind: :folder, meta: "Folder" },
    { id: "img-2288", name: "IMG_2288.jpg", kind: :file, meta: "1.9 MB", content_type: "image/jpeg", modified_on: "2026-02-27" },
    { id: "img-2290", name: "IMG_2290.jpg", kind: :file, meta: "2.2 MB", content_type: "image/jpeg", modified_on: "2026-02-27" },
    { id: "img-2291", name: "IMG_2291.jpg", kind: :file, meta: "2.0 MB", content_type: "image/jpeg", modified_on: "2026-02-27" },
    { id: "img-2292", name: "IMG_2292.jpg", kind: :file, meta: "2.5 MB", content_type: "image/jpeg", modified_on: "2026-02-27" }
  ].freeze

  SELECTED_CARD_IDS = %w[img-2242 img-2243].freeze

  BASE_TREE = [
    { label: "Home", depth: 0, active: true },
    { label: "Family", depth: 0 },
    { label: "Photos", depth: 1 },
    { label: "Videos", depth: 1 },
    { label: "Work", depth: 0 },
    { label: "Receipts", depth: 1 },
    { label: "Archive", depth: 0 }
  ].freeze

  FORBIDDEN_TREE = [
    { label: "Home", depth: 0 },
    { label: "Family", depth: 0 },
    { label: "Photos", depth: 1 },
    { label: "Private archive (forbidden)", depth: 1, active: true, forbidden: true }
  ].freeze

  def index
    @state = params[:state]
    @selected_state = @state == "selected"
    @forbidden_state = @state == "forbidden"

    @breadcrumbs = @forbidden_state ? [ "Home", "Family", "Private archive" ] : [ "Home", "Family", "Photos" ]
    @folder_tree = @forbidden_state ? FORBIDDEN_TREE : BASE_TREE
    @cards = FILE_CARDS
    @selected_card_ids = @selected_state ? SELECTED_CARD_IDS : []
    @details_card = @cards.find { |card| card[:id] == SELECTED_CARD_IDS.first }
  end
end
