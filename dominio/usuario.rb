require_relative 'errores/errores_usuario'

class Usuario
  attr_reader :email, :chat, :nombre, :apellido, :updated_on, :created_on
  attr_accessor :id

  EMAIL_VALIDO_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i
  NOMBRE_APELLIDO_VALIDO_REGEX = /\A[a-zA-Z]+\z/

  def initialize(email, chat, nombre, apellido)
    raise UsuarioSinChatError if chat.nil?

    validar_campos(email, nombre, apellido)

    @email = email
    @chat = chat
    @nombre = nombre
    @apellido = apellido
  end

  private

  def validar_campos(email, nombre, apellido)
    raise MailFormatoInvalidoError unless email =~ EMAIL_VALIDO_REGEX
    raise NombreVacioError if nombre.strip.empty?
    raise ApellidoVacioError if apellido.strip.empty?
    return if nombre =~ NOMBRE_APELLIDO_VALIDO_REGEX && apellido =~ NOMBRE_APELLIDO_VALIDO_REGEX

    raise NombreApellidoConNumerosError
  end
end
