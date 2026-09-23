class JobApplication
  include ActiveModel::Validations

  attr_accessor :applicant, :job_offer, :id, :updated_on, :created_on

  validates :applicant, :job_offer, presence: true

  def initialize(applicant, offer, id = nil)
    @applicant = applicant
    @job_offer = offer
    @id = id
    validate!
  end

  def process(mailer)
    mailer.send_contact_info_email(@applicant.email, @job_offer)
  end

  def ==(other)
    other.is_a?(JobApplication) &&
      @applicant == other.applicant &&
      @job_offer == other.job_offer
  end
end
