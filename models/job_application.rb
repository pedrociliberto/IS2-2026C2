class JobApplication
  include ActiveModel::Validations

  attr_accessor :applicant_first_name, :applicant_last_name, :applicant_email, :applicant_birthdate, :job_offer, :id,
                :updated_on, :created_on

  validates :applicant_first_name, :applicant_last_name, :applicant_email, :applicant_birthdate, :job_offer,
            presence: true

  def initialize(first_name, last_name, email, birthdate, offer, id = nil) # rubocop:disable Metrics/ParameterLists
    @applicant_first_name = first_name
    @applicant_last_name = last_name
    @applicant_email = email
    @applicant_birthdate = birthdate
    @job_offer = offer
    @id = id
    validate!
  end

  def self.create_for(first_name, last_name, email, birthdate, offer)
    JobApplication.new(first_name, last_name, email, birthdate, offer)
  end

  def process
    JobVacancy::App.deliver(:notification, :contact_info_email, self)
  end

  def ==(other)
    other.is_a?(JobApplication) &&
      @applicant_first_name == other.applicant_first_name &&
      @applicant_last_name == other.applicant_last_name &&
      @applicant_email == other.applicant_email &&
      @applicant_birthdate == other.applicant_birthdate &&
      @job_offer == other.job_offer
  end
end
