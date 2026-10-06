class JobOfferForm
  attr_accessor :id, :title, :location, :experience, :expiration_date, :description

  def self.from(a_job_offer)
    form = JobOfferForm.new
    form.id = a_job_offer.id
    form.title = a_job_offer.title
    form.location = a_job_offer.location
    form.experience = a_job_offer.required_experience
    form.expiration_date = a_job_offer.expiration_date
    form.description = a_job_offer.description
    form
  end
end
