class Usuario
  attr_reader :email, :chat_id, :nombre, :apellido, :updated_on, :created_on
  attr_accessor :id

  def initialize(email, chat_id, nombre = nil, apellido = nil)
    @email = email
    @chat_id = chat_id
    @nombre = nombre
    @apellido = apellido
  end
end
