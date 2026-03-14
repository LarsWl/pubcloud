admin_email    = ENV.fetch("SEED_ADMIN_EMAIL", "admin@pubcloud.local")
admin_password = ENV.fetch("SEED_ADMIN_PASSWORD", "change-me-now")

admin = User.find_or_create_by!(email: admin_email) do |user|
  user.password              = admin_password
  user.password_confirmation = admin_password
  user.global_role           = :admin
end

# Root folders
family  = Folder.find_or_create_by!(name: "Family",  owner: admin, parent: nil)
work    = Folder.find_or_create_by!(name: "Work",    owner: admin, parent: nil)
_archive = Folder.find_or_create_by!(name: "Archive", owner: admin, parent: nil)

# Nested folders
photos   = Folder.find_or_create_by!(name: "Photos",   owner: admin, parent: family)
_videos  = Folder.find_or_create_by!(name: "Videos",   owner: admin, parent: family)
_receipts = Folder.find_or_create_by!(name: "Receipts", owner: admin, parent: work)

# Files inside Photos
[
  { name: "IMG_2241.jpg", content_type: "image/jpeg", size: 2_400_000 },
  { name: "IMG_2242.jpg", content_type: "image/jpeg", size: 2_100_000 },
  { name: "IMG_2243.jpg", content_type: "image/jpeg", size: 2_800_000 },
  { name: "IMG_2244.jpg", content_type: "image/jpeg", size: 2_300_000 }
].each do |attrs|
  sf = StoredFile.find_or_create_by!(name: attrs[:name], owner: admin, folder: photos)
  unless sf.file.attached?
    sf.file.attach(
      io: StringIO.new("x" * attrs[:size]),
      filename: attrs[:name],
      content_type: attrs[:content_type]
    )
  end
end
