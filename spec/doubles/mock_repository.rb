class MockRepository
  def initialize
    @elements = {}
  end

  def save(a_record)
    if a_record.id.nil?
      next_id = (@elementos.keys.select { |id| id.is_a?(Integer) }.max || 0).next
      a_record.id = next_id
    end

    @elements[a_record.id] = a_record
    a_record
  end

  def find(id)
    return @elements[id] if @elements.key?(id)
  end
end
