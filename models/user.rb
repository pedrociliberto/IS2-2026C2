class User
  include ActiveModel::Validations

  attr_accessor :id, :name, :email, :crypted_password, :updated_on, :created_on

  VALID_EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i
  VALID_PASSWORD_REGEX = /\A(?=.*[A-Z])(?=.*[0-9]).{10,}\z/
  PASSWORD_INVALID_FORMAT_ERROR = 'Password invalid format'.freeze

  validates :name, :crypted_password, presence: true
  validates :email, format: { with: VALID_EMAIL_REGEX,
                              message: 'invalid format' }

  def initialize(name, email, crypted_password)
    @name = name
    @email = email
    @crypted_password = crypted_password
    validate!
  end

  def self.register_with_strong_password(name, email, password)
    user = User.new(name, email, Crypto.encrypt(password))
    validate_password_strength(password)
    user
  rescue ActiveModel::ValidationError => e
    e.model.errors.add(:base, PASSWORD_INVALID_FORMAT_ERROR) unless password.to_s.match?(VALID_PASSWORD_REGEX)
    raise e
  end

  def establish_temporary_password(mailer, password_generator)
    temporary_password = password_generator.generate_secure_password
    self.crypted_password = Crypto.encrypt(temporary_password)
    mailer.send_password_recovery_email(self, temporary_password)
  end

  def update_profile(name, password)
    candidate = if password.present?
                  User.register_with_strong_password(name, email, password)
                else
                  User.new(name, email, crypted_password)
                end
    @name = candidate.name
    @crypted_password = candidate.crypted_password
  end

  def has_password?(password)
    Crypto.decrypt(crypted_password) == password
  end


  def self.validate_password_strength(password)
    raise PasswordError unless password.to_s.match?(VALID_PASSWORD_REGEX)
  end
  private_class_method :validate_password_strength
  
end
