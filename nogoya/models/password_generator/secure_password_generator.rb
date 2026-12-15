class SecurePasswordGenerator < PasswordGenerator
  require 'securerandom'
  UPPERCASES = ('A'..'Z').to_a
  NUMBERS = ('0'..'9').to_a
  LOWERCASES = ('a'..'z').to_a
  ALL_CHARS = UPPERCASES + NUMBERS + LOWERCASES
  PENDING_CHARS_LENGTH = 7

  def generate_secure_password
    password_chars = [
      LOWERCASES.sample(random: SecureRandom),
      UPPERCASES.sample(random: SecureRandom),
      NUMBERS.sample(random: SecureRandom)
    ]

    PENDING_CHARS_LENGTH.times do
      password_chars << ALL_CHARS.sample(random: SecureRandom)
    end

    password_chars.shuffle(random: SecureRandom).join
  end
end
