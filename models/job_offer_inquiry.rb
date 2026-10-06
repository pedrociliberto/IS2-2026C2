class JobOfferInquiry
  include ActiveModel::Validations
  attr_reader :job_offer, :name, :last_name, :email, :description

  validates :name, :last_name, :email, :description, presence: true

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
