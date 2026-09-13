class DateProvider
  MSG_NOT_IMPLEMENTED = 'Subclasses must implement the current_date method'.freeze

  def current_date
    raise NotImplementedError, MSG_NOT_IMPLEMENTED
  end
end
