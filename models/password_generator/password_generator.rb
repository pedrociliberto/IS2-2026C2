class PasswordGenerator
  MSG_NOT_IMPLEMENTED = 'Subclasses must implement the generate_secure_password method'.freeze

  def generate_secure_password
    raise NotImplementedError, MSG_NOT_IMPLEMENTED
  end
end
