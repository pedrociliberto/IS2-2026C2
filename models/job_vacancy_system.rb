class JobVacancySystem
  def initialize(job_offer_repository, job_application_repository = nil)
    @job_offer_repository = job_offer_repository
    @job_application_repository = job_application_repository
  end

  def apply_to_job_offer(first_name, last_name, email, birthdate, job_offer_id)
    job_offer = @job_offer_repository.find(job_offer_id)
    job_application = JobApplication.new(first_name, last_name, email, birthdate, job_offer)
    @job_application_repository.save(job_application)
    job_application.process
    job_application
  end
end
