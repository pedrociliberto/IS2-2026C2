class JobOfferExperience
  NO_REQUIRED_EXPERIENCE = 0
  THRESHOLD_REQUIRED_EXPERIENCE = 40
  MUST_BE_NATURAL_NUMBER_ERROR = 'Must be a natural number'.freeze
  CANT_BE_GREATER_THAN_40_YEARS_ERROR = "Can't be greater than 40 years".freeze

  attr_reader :years

  def initialize(years)
    @years = validate_required_years_of_experience(years)
  end

  def ==(other)
    other.is_a?(JobOfferExperience) && @years == other.years
  end

  private

  def validate_required_years_of_experience(years)
    return NO_REQUIRED_EXPERIENCE if experience_not_filled?(years)

    assert_required_experience_is_not_decimal(years)
    years_of_experience_as_a_number = convert_required_experience(years)
    assert_required_experience_is_not_negative(years_of_experience_as_a_number)
    assert_required_experience_is_lower_than_threshold(years_of_experience_as_a_number)

    years_of_experience_as_a_number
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
