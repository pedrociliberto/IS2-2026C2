class MockPasswordGenerator
  DEFAULT_PASSWORD = 'TemporaryPassword12345'.freeze

  attr_reader :mock_password

  def initialize(mock_password = DEFAULT_PASSWORD)
    @mock_password = mock_password
  end

  def generate_secure_password
    @mock_password
  end
end
