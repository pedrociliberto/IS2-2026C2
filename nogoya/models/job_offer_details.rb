require_relative '../models/job_offer_experience'

class JobOfferDetails
  attr_accessor :user
  attr_reader :title, :location, :description, :experience

  def initialize(user, title, location = nil, description = nil, experience = nil)
    @user = user
    @title = title
    @location = location
    @description = description
    @experience = JobOfferExperience.new(experience)
  end

  def owner
    @user
  end

  def user_id
    @user.id
  end

  def required_experience
    @experience.years
  end

  def ==(other)
    other.is_a?(JobOfferDetails) &&
      user_id == other.user_id &&
      @title == other.title &&
      @location == other.location &&
      @description == other.description &&
      @experience == other.experience
  end
end
