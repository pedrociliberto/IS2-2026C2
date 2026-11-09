class UsuarioSinChatError < StandardError
  def initialize
    super('Un usuario no puede existir sin un chat')
  end
end

class Usuario
  attr_reader :email, :chat, :nombre, :apellido, :updated_on, :created_on
  attr_accessor :id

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
    return if email.include?('@') && email.include?('.com')

    raise 'Formato de correo electrónico inválido'
  end
end
