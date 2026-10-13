require_relative '../../models/password_generator/password_generator'

class MockPasswordGenerator < PasswordGenerator
  DEFAULT_PASSWORD = 'TemporaryPassword12345'.freeze
  VALID_PASSWORD_REGEX = /\A(?=.*[A-Z])(?=.*[0-9]).{10,}\z/

  attr_reader :mock_password

  def initialize(mock_password = DEFAULT_PASSWORD)
    super()
    assert_password_is_secure(mock_password)
    @mock_password = mock_password
  end

  def generate_secure_password
    @mock_password
  end

  private

  def assert_password_is_secure(password)
    raise PasswordError unless password.to_s.match?(VALID_PASSWORD_REGEX)
  end
end
