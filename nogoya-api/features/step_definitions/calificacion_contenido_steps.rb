require 'erb'

MENSAJES_CALIFICACION = {
  usuario_no_registrado: 'El usuario no está registrado',
  contenido_inexistente: 'El contenido no existe',
  puntaje_invalido: 'La calificación debe ser un puntaje del 1 al 5',
  no_calificable: 'Se debe calificar una película o episodio'
}.freeze

def conector_telegram_mock
  Sinatra::Application.settings.conector_telegram
end

def guardar_solicitudes_previas
  @solicitudes_previas = conector_telegram_mock.solicitudes.transform_values(&:dup)
end

def solicitudes_previas(email, id_contenido)
  (@solicitudes_previas[email] || {})[id_contenido] || 0
end

def calificar_contenido(email, id_contenido, puntaje)
  @email = email
  @id_contenido = id_contenido
  guardar_solicitudes_previas
  payload = { email:, id_contenido:, puntaje: }
  @response = Faraday.post('/calificaciones', payload.to_json, HEADERS_JSON)
  Faraday.post('/usuarios/123/solicitudes-calificacion/pendiente', {}, HEADERS_JSON)
end

def calificacion_de(email, id_contenido)
  email = ERB::Util.url_encode(email)
  id_contenido = ERB::Util.url_encode(id_contenido)
  ruta = "/calificaciones?email=#{email}&id_contenido=#{id_contenido}"
  respuesta = Faraday.get(ruta, nil, HEADERS_JSON)
  return nil unless respuesta.status == 200

  JSON.parse(respuesta.body)['puntaje']
end

def calificaciones_de(email)
  ruta = "/calificaciones?email=#{ERB::Util.url_encode(email)}"
  respuesta = Faraday.get(ruta, nil, HEADERS_JSON)
  expect(respuesta.status).to eq(200)
  JSON.parse(respuesta.body)
end

Dado(
  'que existe el capítulo {string} número {int} de la temporada {int} ' \
  'de la serie {string} con identificador {string}'
) do |id_capitulo, numero, temporada, titulo, id_serie|
  episodio = SERIE_POR_DEFECTO.merge(id_serie:, id_episodio: id_capitulo,
                                     numero_episodio: numero, temporada:, titulo_serie: titulo)
  registrar_episodio_de_serie(episodio)
end

Dado('que {string} vio el contenido {string}') do |email, id_contenido|
  notificar_visualizacion(email, id_contenido)
  expect(@response.status).to eq(201)
end

Dado('calificó el contenido {string} con {int}') do |id_contenido, puntaje|
  calificar_contenido(@email, id_contenido, puntaje)
  expect(@response.status).to eq(201)
end

Dado('volvió a ver el contenido {string}') do |id_contenido|
  notificar_visualizacion(@email, id_contenido)
  expect(@response.status).to eq(201)
end

Dado('que no existe un usuario registrado en el sistema con mail {string}') do |email|
  usuarios = JSON.parse(Faraday.get('/usuarios').body)
  expect(usuarios.map { |usuario| usuario['email'] }).not_to include(email)
end

Cuando('{string} califica el contenido {string} con {int}') do |email, id_contenido, puntaje|
  calificar_contenido(email, id_contenido, puntaje)
end

Cuando('{string} califica el contenido {string} con {string}') do |email, id_contenido, puntaje|
  calificar_contenido(email, id_contenido, puntaje)
end

Entonces('se le solicita a {string} que califique el contenido {string}') do |email, id_contenido|
  expect(@response.status).to eq(201)
  enviadas = conector_telegram_mock.solicitudes[email][id_contenido]
  expect(enviadas).to eq(solicitudes_previas(email, id_contenido) + 1)
end

Entonces('no se le solicita a {string} que califique ' \
         'el contenido {string}') do |email, id_contenido|
  expect(@response.status).to eq(201)
  enviadas = conector_telegram_mock.solicitudes[email][id_contenido]
  expect(enviadas).to eq(solicitudes_previas(email, id_contenido))
end

Entonces('las opciones de calificación para {string} son 1, 2, 3, 4 y 5') do |email|
  expect(conector_telegram_mock.opciones_de_calificacion[email]).to eq([1, 2, 3, 4, 5])
end

Entonces('la calificación se registra exitosamente') do
  expect(@response.status).to eq(201)
end

Entonces('la calificación de {string} para {string} es {int}') do |email, id_contenido, puntaje|
  expect(calificacion_de(email, id_contenido)).to eq(puntaje)
end

Entonces('{string} tiene una única calificación para {string}') do |email, id_contenido|
  calificaciones = calificaciones_de(email).select do |calificacion|
    calificacion['id_contenido'] == id_contenido
  end
  expect(calificaciones.size).to eq(1)
end

Entonces('la calificación es rechazada') do
  expect([400, 404]).to include(@response.status)
  expect(JSON.parse(@response.body)['error']).not_to be_nil
end

Entonces('la calificación no se registra') do
  expect(calificacion_de(@email, @id_contenido)).to be_nil
end
