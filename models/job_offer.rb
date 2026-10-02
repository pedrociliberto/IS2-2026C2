class JobOffer
  include ActiveModel::Validations

  attr_accessor :id, :user, :user_id, :title,
                :location, :experience, :description, :is_active,
                :updated_on, :created_on

  validates :title, presence: true

  def initialize(data = {})
    @id = data[:id]
    @title = data[:title]
    @location = data[:location]
    @experience = convert_required_experience(data[:experience])
    @description = data[:description]
    @is_active = data[:is_active]
    @updated_on = data[:updated_on]
    @created_on = data[:created_on]
    @user_id = data[:user_id]
    validate!
  end

  def owner
    user
  end

  def owner=(a_user)
    self.user = a_user
  end

  def activate
    self.is_active = true
  end

  def deactivate
    self.is_active = false
  end

  def old_offer?
    (Date.today - updated_on) >= 30
  end

  def ==(other)
    other.is_a?(JobOffer) &&
      @title == other.title &&
      @location == other.location &&
      @experience == other.experience &&
      @description == other.description &&
      @is_active == other.is_active &&
      @user_id == other.user_id
  end

  private

  def convert_required_experience(experience)
    experience = experience ? experience.to_i : 0
    raise MustBeNaturalNumberError, 'Must be a natural number' if experience.negative?

    experience
  end
end
