class StoredFileCard
  def initialize(stored_file)
    @f = stored_file
  end

  def to_h
    {
      id:           @f.id.to_s,
      name:         @f.name,
      kind:         :file,
      meta:         meta_label,
      content_type: @f.file.blob&.content_type,
      modified_on:  @f.updated_at.strftime("%Y-%m-%d")
    }
  end

  private

  def meta_label
    return "—" unless @f.file.attached?

    format_bytes(@f.file.blob.byte_size)
  end

  def format_bytes(bytes)
    units = %w[B KB MB GB]
    exp   = [(Math.log10([ bytes, 1 ].max) / 3).floor, units.length - 1].min
    "%.1f %s" % [ bytes.to_f / (1000**exp), units[exp] ]
  end
end
