class JobVacancySystem
  MSG_ALREADY_APPLIED_ERROR = 'Already applied with this email'.freeze

  def initialize(job_offer_repository, job_application_repository, date_provider, mailer)
    @job_offer_repository = job_offer_repository
    @job_application_repository = job_application_repository
    @date_provider = date_provider
    @mailer = mailer
  end

  def apply_to_job_offer(first_name, last_name, email, birthdate, job_offer_id)
    job_offer = rescue_job_offer(job_offer_id)
    decapitalized_email = decapitalize_email(email)
    assert_applicant_email_uniqueness(decapitalized_email, job_offer)
    applicant = Applicant.new(first_name, last_name, decapitalized_email, birthdate, @date_provider.current_date)
    job_application = JobApplication.new(applicant, job_offer)
    @job_application_repository.save(job_application)
    job_application.process(@mailer)
    job_application
  end

  def applicants_for_job_offer(job_offer_id)
    job_offer = rescue_job_offer(job_offer_id)
    applications = @job_application_repository.find_by_job_offer(job_offer)
    applications.map(&:applicant)
  end

  def rescue_job_offer(job_offer_id)
    @job_offer_repository.find(job_offer_id)
  end

  def delete_job_offer(job_offer_id)
    job_offer = rescue_job_offer(job_offer_id)
    applications = @job_application_repository.find_by_job_offer(job_offer)
    applications.each do |application|
      @job_application_repository.destroy(application)
    end
    @job_offer_repository.destroy(job_offer)
  end

  private

  def decapitalize_email(email)
    email.downcase
  end

  def assert_applicant_email_uniqueness(email, job_offer)
    existing_application = @job_application_repository.find_existing_application(job_offer, email)
    raise ApplicationAlreadyExistsError, MSG_ALREADY_APPLIED_ERROR if existing_application
  end
end
