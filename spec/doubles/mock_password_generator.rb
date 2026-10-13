require_relative '../../models/password_generator/password_generator'

class MockPasswordGenerator < PasswordGenerator
  DEFAULT_PASSWORD = 'TemporaryPassword12345'.freeze

  attr_reader :mock_password

  def initialize(mock_password = DEFAULT_PASSWORD)
    super()
    @mock_password = mock_password
  end

  def generate_secure_password
    @mock_password
  end
end
