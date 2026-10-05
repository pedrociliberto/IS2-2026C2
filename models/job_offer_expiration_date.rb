class JobOfferExpirationDate
  attr_reader :expiration_date

  def initialize(expiration_date, _current_date)
    @expiration_date = parse_date(expiration_date)
  end

  private

  def parse_date(date)
    return nil if date.nil?

    Date.parse(date.to_s)
  end
end
