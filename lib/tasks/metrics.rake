namespace :metrics do
  desc "Print basic storage usage metrics for Active Storage blobs"
  task storage: :environment do
    total_bytes = ActiveStorage::Blob.sum(:byte_size)
    total_files = ActiveStorage::Blob.count
    video_bytes = ActiveStorage::Blob.where("content_type LIKE ?", "video/%").sum(:byte_size)
    audio_bytes = ActiveStorage::Blob.where("content_type LIKE ?", "audio/%").sum(:byte_size)
    media_bytes = video_bytes + audio_bytes
    other_bytes = total_bytes - media_bytes

    puts "Storage metrics"
    puts "--------------"
    puts "Total files: #{total_files}"
    puts "Total used: #{ActiveSupport::NumberHelper.number_to_human_size(total_bytes)}"
    puts "Media used: #{ActiveSupport::NumberHelper.number_to_human_size(media_bytes)}"
    puts "Other used: #{ActiveSupport::NumberHelper.number_to_human_size(other_bytes)}"
  end
end
