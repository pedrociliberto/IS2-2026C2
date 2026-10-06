class JobOfferExpirationDate
  MUST_BE_A_DATE_AFTER_TODAY_ERROR = 'Must be a date after today'.freeze

  attr_reader :expiration_date

  def initialize(expiration_date, current_date)
    assert_expiration_date_is_in_the_future(expiration_date, current_date)
    @expiration_date = expiration_date
  end

  def has_passed?(current_date)
    !@expiration_date.nil? && @expiration_date < current_date
  end

  private

  def assert_expiration_date_is_in_the_future(expiration_date, current_date)
    if !expiration_date.nil? && expiration_date <= current_date
      raise ExpirationDateInPastError,
            MUST_BE_A_DATE_AFTER_TODAY_ERROR
    end
  end
end
