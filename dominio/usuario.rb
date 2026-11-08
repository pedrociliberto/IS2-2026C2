class Usuario
  attr_reader :email, :chat_id, :updated_on, :created_on
  attr_accessor :id

  def initialize(email, chat_id, id = nil)
    @email = email
    @chat_id = chat_id
    @id = id
  end
end
