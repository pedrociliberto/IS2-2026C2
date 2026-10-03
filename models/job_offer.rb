class JobOffer
  NO_REQUIRED_EXPERIENCE = 0
  THRESHOLD_REQUIRED_EXPERIENCE = 40
  MUST_BE_NATURAL_NUMBER_ERROR = 'Must be a natural number'.freeze
  CANT_BE_GREATER_THAN_40_YEARS_ERROR = "Can't be greater than 40 years".freeze

  include ActiveModel::Validations

  attr_accessor :id, :user, :user_id, :title,
                :location, :experience, :description, :is_active,
                :updated_on, :created_on

  validates :title, presence: true

  def initialize(data = {})
    @id = data[:id]
    @title = data[:title]
    @location = data[:location]
    @experience = validate_required_experience(data[:experience])
    @description = data[:description]
    @is_active = data[:is_active]
    @updated_on = data[:updated_on]
    @created_on = data[:created_on]
    @user_id = data[:user_id]
    validate!
  end

  def owner
    user
  end

  def owner=(a_user)
    self.user = a_user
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

  def ==(other)
    other.is_a?(JobOffer) &&
      @title == other.title &&
      @location == other.location &&
      @experience == other.experience &&
      @description == other.description &&
      @is_active == other.is_active &&
      @user_id == other.user_id
  end

  private

  def validate_required_experience(experience)
    return NO_REQUIRED_EXPERIENCE if experience_not_filled?(experience)

    assert_required_experience_is_not_decimal(experience)
    experience_as_a_number = convert_required_experience(experience)
    assert_required_experience_is_not_negative(experience_as_a_number)
    assert_required_experience_is_lower_than_threshold(experience_as_a_number)

    experience_as_a_number
  end

  def experience_not_filled?(experience)
    experience.nil? || experience.to_s.strip.empty?
  end

  def convert_required_experience(experience)
    Integer(experience)
  rescue StandardError
    raise_must_be_natural_number_error
  end

  def assert_required_experience_is_not_decimal(experience)
    raise_must_be_natural_number_error if experience.is_a?(Float)
  end

  def assert_required_experience_is_not_negative(experience)
    raise_must_be_natural_number_error if experience.negative?
  end

  def assert_required_experience_is_lower_than_threshold(experience)
    if experience > THRESHOLD_REQUIRED_EXPERIENCE
      raise MustBeLowerThanThresholdError,
            CANT_BE_GREATER_THAN_40_YEARS_ERROR
    end
  end

  def raise_must_be_natural_number_error
    raise MustBeNaturalNumberError, MUST_BE_NATURAL_NUMBER_ERROR
  end
end
