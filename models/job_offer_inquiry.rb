class JobOfferInquiry
  attr_reader :name, :last_name, :email, :description

  def initialize(name, last_name, email, description)
    @name = name
    @last_name = last_name
    @email = email
    @description = description
  end
end
