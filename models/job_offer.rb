require_relative '../models/job_offer_details'
require_relative '../models/job_offer_expiration_date'

class JobOffer
  include ActiveModel::Validations

  attr_accessor :id, :is_active, :updated_on, :created_on
  attr_reader :details

  validates :title, :expiration_date, presence: true

  def initialize(details, expiration_date, current_date, is_active = nil, id = nil)
    @details = details
    @expiration_date = JobOfferExpirationDate.new(expiration_date, current_date)
    @is_active = is_active
    @id = id
    validate!
  end

  def title
    @details.title
  end

  def location
    @details.location
  end

  def description
    @details.description
  end

  def experience
    @details.experience
  end

  def expiration_date
    @expiration_date.expiration_date
  end

  def owner
    user
  end

  def user
    @details.user
  end

  def user_id
    @details.user_id
  end

  def required_experience
    @details.required_experience
  end

  def activate
    self.is_active = true
  end

  def deactivate
    self.is_active = false
  end

  def old_offer?
    (Date.today - updated_on) >= 30
  end

  def is_expired?(current_date)
    !@expiration_date.nil? && @expiration_date.has_passed?(current_date)
  end

  def ==(other)
    other.is_a?(JobOffer) &&
      @details == other.details &&
      @expiration_date.expiration_date == other.expiration_date &&
      @is_active == other.is_active
  end

  def can_be_activated?(current_date)
    !is_expired?(current_date) && !is_active
  end
end
