class User
  include ActiveModel::Validations

  attr_accessor :id, :name, :email, :crypted_password, :updated_on, :created_on

  VALID_EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i
  MIN_LEN_PASSWORD = 10

  validates :name, :crypted_password, presence: true
  validates :email, presence: true, format: { with: VALID_EMAIL_REGEX,
                                              message: 'invalid' }

  def initialize(data = {})
    @id = data[:id]
    @name = data[:name]
    @email = data[:email]
    @crypted_password = if data[:password].nil?
                          data[:crypted_password]
                        else
                          Crypto.encrypt(data[:password])
                        end
    @updated_on = data[:updated_on]
    @created_on = data[:created_on]

    validate!
    validate_password(data[:password])
  end

  def has_password?(password)
    Crypto.decrypt(crypted_password) == password
  end

  private

  def validate_password(password)
    return if password.nil?
    raise PasswordError unless long_enough?(password) && has_uppercase?(password) && has_number?(password)
  end

  def long_enough?(password)
    password.length >= MIN_LEN_PASSWORD
  end

  def has_uppercase?(password)
    password.match?(/[A-Z]/)
  end

  def has_number?(password)
    password.match?(/[0-9]/)
  end
end
