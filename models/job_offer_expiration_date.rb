class JobOfferExpirationDate
  attr_reader :expiration_date

  def initialize(expiration_date, _current_date)
    @expiration_date = expiration_date
  end
end
