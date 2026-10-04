class User
  include ActiveModel::Validations

  attr_accessor :id, :name, :email, :crypted_password, :updated_on, :created_on

  VALID_EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i
  VALID_PASSWORD_REGEX = /\A(?=.*[A-Z])(?=.*[0-9]).{10,}\z/

  validates :name, :crypted_password, presence: true
  validates :email, format: { with: VALID_EMAIL_REGEX,
                              message: 'invalid format' }

  def initialize(name, email, crypted_password)
    @name = name
    @email = email
    @crypted_password = crypted_password
    validate!
  end

  def self.register(name, email, password)
    user = User.new(name, email, Crypto.encrypt(password))
    validate_password(password)
    user
  rescue ActiveModel::ValidationError => e
    e.model.errors.add(:base, 'Password invalid format') unless password.to_s.match?(VALID_PASSWORD_REGEX)
    raise e
  end

  def has_password?(password)
    Crypto.decrypt(crypted_password) == password
  end

  def self.validate_password(password)
    raise PasswordError unless password.to_s.match?(VALID_PASSWORD_REGEX)
  end
  private_class_method :validate_password
end
