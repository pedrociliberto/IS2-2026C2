class JobOfferError < StandardError
  SUBCLASSES_MUST_IMPLEMENT_ERROR = 'Subclasses must implement'.freeze

  def for_symbol
    raise NotImplementedError, SUBCLASSES_MUST_IMPLEMENT_ERROR
  end
end

class MustBeNaturalNumberError < StandardError
  def for_symbol
    :experience
  end
end

class MustBeLowerThanThresholdError < StandardError
  def for_symbol
    :experience
  end
end

class ExpirationDateInPastError < StandardError
  def for_symbol
    :expiration_date
  end
end
