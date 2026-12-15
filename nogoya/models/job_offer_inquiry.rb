class JobOfferInquiry
  include ActiveModel::Validations
  attr_reader :job_offer, :name, :last_name, :email, :description

  LONG_DESCRIPTION_ERROR = 'cannot be longer than 500 characters'.freeze
  MAX_DESCRIPTION_LEN = 500

  validates :name, :last_name, :email, :description, presence: true
  validates :description, length: { maximum: MAX_DESCRIPTION_LEN, message: LONG_DESCRIPTION_ERROR }

  def initialize(job_offer, name, last_name, email, description)
    @job_offer = job_offer
    @name = name
    @last_name = last_name
    @email = email
    @description = description
    validate!
  end

  def process(mailer)
    mailer.send_inquiry_email(job_offer, self)
  end
end
