require_relative '../models/job_offer_parameters'

class JobVacancySystem
  MSG_ALREADY_APPLIED_ERROR = 'Already applied with this email'.freeze
  MSG_JOB_OFFER_NOT_FOUND_ERROR = 'Job offer not found'.freeze

  attr_accessor :date_provider

  def initialize(job_offer_repository, job_application_repository, user_repository, date_provider, mailer)
    @job_offer_repository = job_offer_repository
    @job_application_repository = job_application_repository
    @user_repository = user_repository
    @date_provider = date_provider
    @mailer = mailer
  end

  def register_user(name, email, password)
    user = User.register_with_strong_password(name, email, password)
    save_user(user)
    user
  end

  def active_job_offers
    current_date = @date_provider.current_date
    deactivate_expired_offers(current_date)
    @job_offer_repository.all_active_not_expired(current_date)
  end

  def search_active_not_expired_job_offers(title)
    @job_offer_repository.search_active_not_expired_by_title(title, @date_provider.current_date)
  end

  def edit_user_profile(user_id, name, password = nil)
    user = @user_repository.find(user_id)
    user.update_profile(name, password)
    save_user(user)
    user
  end

  def create_job_offer(job_offer_parameters)
    details = JobOfferDetails.new(job_offer_parameters.owner, job_offer_parameters.title, job_offer_parameters.location,
                                  job_offer_parameters.description, job_offer_parameters.experience)
    job_offer = JobOffer.new(details, job_offer_parameters.expiration_date, @date_provider.current_date)
    @job_offer_repository.save(job_offer)
    job_offer
  end

  def apply_to_job_offer(first_name, last_name, email, birthdate, job_offer_id)
    job_offer = rescue_job_offer(job_offer_id)
    decapitalized_email = decapitalize_email(email)
    assert_applicant_email_uniqueness(decapitalized_email, job_offer)
    applicant = Applicant.new(first_name, last_name, decapitalized_email, birthdate, @date_provider.current_date)
    job_application = JobApplication.new(applicant, job_offer, @date_provider.current_date)
    @job_application_repository.save(job_application)
    job_application.process(@mailer)
    job_application
  end

  def applicants_for_job_offer(job_offer_id)
    job_offer = rescue_job_offer(job_offer_id)
    applications = rescue_applications_by_job_offer(job_offer)
    applications.map(&:applicant)
  end

  def rescue_job_offer(job_offer_id)
    @job_offer_repository.find(job_offer_id)
  rescue StandardError
    raise JobOfferNotFoundError, MSG_JOB_OFFER_NOT_FOUND_ERROR
  end

  def delete_job_offer(job_offer_id)
    job_offer = rescue_job_offer(job_offer_id)
    applications = rescue_applications_by_job_offer(job_offer)
    applications.each do |application|
      @job_application_repository.destroy(application)
    end
    @job_offer_repository.destroy(job_offer)
  end

  def inquire(job_offer_id, name, last_name, email, description)
    job_offer = rescue_job_offer(job_offer_id)
    inquiry = JobOfferInquiry.new(job_offer, name, last_name, email, description)
    inquiry.process(@mailer)
  end

  def recover_password(email, password_generator)
    user = @user_repository.find_by_email(email)
    return unless user

    user.establish_temporary_password(@mailer, password_generator)
    save_user(user)
  end

  def passwords_match?(password, password_confirmation)
    password == password_confirmation
  end

  private

  def deactivate_expired_offers(current_date)
    @job_offer_repository.all_active.each do |offer|
      next unless offer.is_expired?(current_date)

      offer.deactivate
      @job_offer_repository.save(offer)
    end
  end

  def rescue_applications_by_job_offer(job_offer)
    @job_application_repository.find_by_job_offer(job_offer)
  end

  def save_user(user)
    @user_repository.save(user)
  end

  def decapitalize_email(email)
    email.downcase
  end

  def assert_applicant_email_uniqueness(email, job_offer)
    existing_application = @job_application_repository.find_existing_application(job_offer, email)
    raise ApplicationAlreadyExistsError, MSG_ALREADY_APPLIED_ERROR if existing_application
  end
end
