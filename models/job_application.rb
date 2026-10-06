class JobApplication
  include ActiveModel::Validations

  OFFER_EXPIRED_ERROR = 'This offer has expired. You can no longer apply to it.'.freeze

  attr_accessor :applicant, :job_offer, :id, :updated_on, :created_on

  validates :applicant, :job_offer, presence: true

  def initialize(applicant, offer, current_date, id = nil)
    assert_offer_is_not_expired(offer, current_date)
    @applicant = applicant
    @job_offer = offer
    @current_date = current_date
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

  def assert_offer_is_not_expired(offer, current_date)
    raise ExpiredJobOfferError, OFFER_EXPIRED_ERROR if !offer.nil? && offer.is_expired?(current_date)
  end
end
