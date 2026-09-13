class Applicant
  include ActiveModel::Validations

  VALID_EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i
  INVALID_EMAIL_MESSAGE = 'is invalid'.freeze

  attr_accessor :first_name, :last_name, :email, :birthdate

  validates :first_name, :last_name, :birthdate, presence: true
  validates :email, format: { with: VALID_EMAIL_REGEX, message: INVALID_EMAIL_MESSAGE }

  def initialize(first_name, last_name, email, birthdate)
    @first_name = first_name
    @last_name = last_name
    @email = email
    @birthdate = birthdate
    validate!
  end

  def ==(other)
    other.is_a?(Applicant) &&
      @first_name == other.first_name &&
      @last_name == other.last_name &&
      @email == other.email &&
      @birthdate == other.birthdate
  end
end
