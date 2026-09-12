class JobApplicationRepository < BaseRepository
  self.table_name = :job_applications
  self.model_class = 'JobApplication'

  protected

  def load_object(a_record)
    job_offer = JobOfferRepository.new.find(a_record[:offer_id])
    JobApplication.new(a_record[:first_name], a_record[:last_name], a_record[:email], a_record[:birthdate],
                       job_offer, a_record[:id])
  end

  def changeset(job_application)
    {
      first_name: job_application.applicant_first_name,
      last_name: job_application.applicant_last_name,
      email: job_application.applicant_email,
      birthdate: job_application.applicant_birthdate,
      offer_id: job_application.job_offer.id
    }
  end
end
