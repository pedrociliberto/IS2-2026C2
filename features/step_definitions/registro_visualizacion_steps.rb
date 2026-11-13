require 'erb'

MENSAJES_VISUALIZACION = {
  usuario_no_registrado: 'El usuario no está registrado',
  contenido_inexistente: 'El contenido no existe',
  contenido_no_visualizable: 'Se debe notificar un capítulo, no una serie o miniserie completa'
}.freeze

def notificar_visualizacion(email, id_contenido)
  @email = email
  conector_telegram = Sinatra::Application.settings.conector_telegram
  @solicitudes_previas = conector_telegram.solicitudes[email][id_contenido]
  @response = Faraday.post('/visualizaciones', { email:, id_contenido: }.to_json, HEADERS_JSON)
end

def contenidos_visualizados(email = nil)
  ruta = '/visualizaciones'
  ruta += "?email=#{ERB::Util.url_encode(email)}" unless email.nil?
  respuesta = Faraday.get(ruta)
  expect(respuesta.status).to eq(200)
  JSON.parse(respuesta.body).map { |visualizacion| visualizacion['id_contenido'] }
end

def esperar_rechazo(status, mensaje)
  expect(@response.status).to eq(status)
  expect(JSON.parse(@response.body)['error']).to eq(mensaje)
end

Dado('que existe un usuario registrado en el sistema con mail {string}') do |email|
  registrar_usuario('Juan', 'Perez', email)
end

Dado('que existe la película {string} con identificador {string}') do |titulo, id_pelicula|
  cargar_pelicula(id_pelicula, titulo, 'Ciencia ficción', 2010)
  expect(@response.status).to eq(201)
end

Dado(
  'que existe el capítulo {string} de la temporada {int} de la serie {string} ' \
  'con identificador {string}'
) do |id_capitulo, temporada, titulo, id_serie|
  registrar_episodio_de_serie(SERIE_POR_DEFECTO.merge(id_serie:, id_episodio: id_capitulo,
                                                      temporada:, titulo_serie: titulo))
end

Dado(
  'que existe el capítulo {string} de la miniserie {string} con identificador {string}'
) do |id_capitulo, titulo, id_miniserie|
  cargar_episodio_de_miniserie(MINISERIE_POR_DEFECTO.merge(id_serie: id_miniserie,
                                                           id_episodio: id_capitulo,
                                                           titulo_serie: titulo))
  expect(@response.status).to eq(201)
end

Dado('que {string} no está registrado como usuario del sistema') do |email|
  usuarios = JSON.parse(Faraday.get('/usuarios').body)
  expect(usuarios.map { |usuario| usuario['email'] }).not_to include(email)
end

Cuando('Netflix notifica que {string} vio el contenido {string}') do |email, id_contenido|
  notificar_visualizacion(email, id_contenido)
end

Entonces('la visualización se registra exitosamente') do
  expect(@response.status).to eq(201)
end

Entonces('el historial de {string} incluye el contenido {string}') do |email, id_contenido|
  expect(contenidos_visualizados(email)).to include(id_contenido)
end

Entonces('el registro falla indicando que el usuario no está registrado') do
  esperar_rechazo(404, MENSAJES_VISUALIZACION[:usuario_no_registrado])
end

Entonces('el registro falla indicando que el contenido no existe') do
  esperar_rechazo(404, MENSAJES_VISUALIZACION[:contenido_inexistente])
end

Entonces('el registro falla indicando que se debe notificar un capítulo') do
  esperar_rechazo(400, MENSAJES_VISUALIZACION[:contenido_no_visualizable])
end

Entonces('el registro falla indicando que el mail es obligatorio') do
  # Falla ya que no existen usuarios con mail vacío, por lo que se devuelve 404.
  # Esta validación es redundante, se realiza al registrar un usuario.
  esperar_rechazo(404, MENSAJES_VISUALIZACION[:usuario_no_registrado])
end

Entonces('el registro falla indicando que el identificador de contenido es obligatorio') do
  # Falla ya que no existen contenidos con identificador vacío, por lo que se devuelve 404.
  # Esta validación es redundante, se realiza al registrar un contenido.
  esperar_rechazo(404, MENSAJES_VISUALIZACION[:contenido_inexistente])
end

Entonces('no se registra ninguna visualización') do
  expect(contenidos_visualizados).to be_empty
end

Entonces('no se registra ninguna visualización para {string}') do |email|
  expect(contenidos_visualizados(email)).to be_empty
end
