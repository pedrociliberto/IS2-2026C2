class Usuario
  attr_reader :email, :chat, :nombre, :apellido, :updated_on, :created_on
  attr_accessor :id

  def initialize(email, chat, nombre, apellido)
    @email = email
    @chat = chat
    @nombre = nombre
    @apellido = apellido
  end
end
