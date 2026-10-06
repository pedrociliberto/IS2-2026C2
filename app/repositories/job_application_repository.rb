class JobApplicationRepository < BaseRepository
  def initialize(date_provider)
    super()
    @date_provider = date_provider
  end

  self.table_name = :job_applications
  self.model_class = 'JobApplication'

  def find_existing_application(job_offer, applicant_email)
    found_record = dataset.first(offer_id: job_offer.id, email: applicant_email)
    return nil if found_record.nil?

    load_object dataset.first(found_record)
  end

  def find_by_job_offer(job_offer)
    found_records = dataset.where(offer_id: job_offer.id)
    found_records.map { |found_record| load_object(found_record) }
  end

  protected

  def load_object(a_record)
    job_offer = JobOfferRepository.new.find(a_record[:offer_id])
    applicant = Applicant.new(a_record[:first_name], a_record[:last_name], a_record[:email], a_record[:birthdate],
                              @date_provider.current_date)
    JobApplication.new(applicant, job_offer, job_offer.expiration_date - 1, a_record[:id])
  end

  def changeset(job_application)
    {
      first_name: job_application.applicant.first_name,
      last_name: job_application.applicant.last_name,
      email: job_application.applicant.email,
      birthdate: job_application.applicant.birthdate,
      offer_id: job_application.job_offer.id
    }
  end
end
