require_relative '../../models/date_provider/date_provider'

class FixedDateProvider < DateProvider
  MSG_INVALID_DATE_FORMAT = 'Invalid date format'.freeze

  attr_reader :current_date

  def initialize(initial_date)
    super()
    assert_date_format(initial_date)
    @current_date = initial_date
  end

  def fix_current_date(date)
    assert_date_format(date)
    @current_date = date
  end

  private

  def assert_date_format(date)
    raise ArgumentError, MSG_INVALID_DATE_FORMAT unless date.is_a?(Date)
  end
end
