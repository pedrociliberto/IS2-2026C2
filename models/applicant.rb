class Applicant
  include ActiveModel::Validations

  VALID_EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i
  INVALID_EMAIL_MESSAGE = 'is invalid'.freeze
  MSG_UNDER_AGE_ERROR = 'Must be at least 18 years old to apply'.freeze
  ADULT_AGE = 18
  MONTHS_IN_A_YEAR = 12

  attr_accessor :first_name, :last_name, :email, :birthdate

  validates :first_name, :last_name, :birthdate, presence: true
  validates :email, format: { with: VALID_EMAIL_REGEX, message: INVALID_EMAIL_MESSAGE }

  def initialize(first_name, last_name, email, birthdate, current_date)
    @first_name = first_name
    @last_name = last_name
    @email = email
    @birthdate = birthdate
    validate!
    assert_is_adult(birthdate, current_date)
  end

  def ==(other)
    other.is_a?(Applicant) &&
      @first_name == other.first_name &&
      @last_name == other.last_name &&
      @email == other.email &&
      @birthdate == other.birthdate
  end

  private

  def assert_is_adult(birthdate, current_date)
    return if current_date.nil? # TODO: Borrar

    unless (birthdate >> (ADULT_AGE * MONTHS_IN_A_YEAR)) <= current_date
      raise ApplicantIsUnderAgeError, MSG_UNDER_AGE_ERROR
    end
  end
end
