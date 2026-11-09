class UsuarioSinChatError < StandardError
  def initialize
    super('Un usuario no puede existir sin un chat')
  end
end

class Usuario
  attr_reader :email, :chat, :nombre, :apellido, :updated_on, :created_on
  attr_accessor :id

  EMAIL_VALIDO_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i

  def initialize(email, chat, nombre, apellido)
    raise UsuarioSinChatError if chat.nil?

    validar_campos(email, nombre, apellido)

    @email = email
    @chat = chat
    @nombre = nombre
    @apellido = apellido
  end

  private

  def validar_campos(email, _nombre, _apellido)
    raise 'Formato de correo electrónico inválido' unless email =~ EMAIL_VALIDO_REGEX
  end
end
