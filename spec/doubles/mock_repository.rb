class MockRepository
  def initialize
    @elements = {}
  end

  def save(a_record)
    if a_record.id.nil?
      next_id = (@elements.keys.select { |id| id.is_a?(Integer) }.max || 0).next
      a_record.id = next_id
    end

    @elements[a_record.id] = a_record
    a_record
  end

  def destroy(a_record)
    @elements.delete(a_record.id)
  end

  def find(id)
    return @elements[id] if @elements.key?(id)
  end

  def find_existing_application(job_offer, applicant_email)
    @elements.values.find do |element|
      element.respond_to?(:job_offer) &&
        element.job_offer == job_offer &&
        element.respond_to?(:applicant) &&
        element.applicant.respond_to?(:email) &&
        element.applicant.email == applicant_email
    end
  end

  def find_by_job_offer(job_offer)
    @elements.values.select do |element|
      element.respond_to?(:job_offer) &&
        element.job_offer == job_offer
    end
  end

  def find_by_email(email)
    @elements.values.find do |element|
      element.respond_to?(:email) && element.email == email
    end
  end

  def all_active
    @elements.values.select do |element|
      element.respond_to?(:is_active) && element.is_active
    end
  end

  def all_active_not_expired(current_date)
    @elements.values.select do |element|
      element.respond_to?(:is_active) && element.is_active && !element.is_expired?(current_date)
    end
  end

  def search_active_not_expired_by_title(title, current_date)
    all_active_not_expired(current_date).select { |offer| offer.title.include?(title) }
  end
end
