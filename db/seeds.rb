admin_email = ENV.fetch("SEED_ADMIN_EMAIL", "admin@pubcloud.local")
admin_password = ENV.fetch("SEED_ADMIN_PASSWORD", "change-me-now")

User.find_or_create_by!(email: admin_email) do |user|
  user.password = admin_password
  user.password_confirmation = admin_password
  user.global_role = :admin
end
#   end
