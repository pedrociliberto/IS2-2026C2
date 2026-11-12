require 'erb'

MENSAJES_CALIFICACION = {
  usuario_no_registrado: 'El usuario no está registrado',
  contenido_inexistente: 'El contenido no existe',
  puntaje_invalido: 'La calificación debe ser un puntaje del 1 al 5',
  no_calificable: 'Se debe calificar una película o episodio'
}.freeze

def calificar_contenido(email, id_contenido, puntaje)
  @email = email
  @id_contenido = id_contenido
  payload = { email:, id_contenido:, puntaje: }
  @response = Faraday.post('/calificaciones', payload.to_json, HEADERS_JSON)
end

def calificacion_de(email, id_contenido)
  email = ERB::Util.url_encode(email)
  id_contenido = ERB::Util.url_encode(id_contenido)
  ruta = "/calificaciones?email=#{email}&id_contenido=#{id_contenido}"
  respuesta = Faraday.get(ruta, nil, HEADERS_JSON)
  return nil unless respuesta.status == 200

  JSON.parse(respuesta.body)['puntaje']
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
  respuesta = Faraday.get("/usuarios/pendientes_calificacion?email=#{ERB::Util.url_encode(email)}", nil, HEADERS_JSON)
  expect(respuesta.status).to eq(200)
  cuerpo = JSON.parse(respuesta.body)
  expect(cuerpo['pendiente_actual']).to eq(id_contenido)
end

Entonces('no se le solicita a {string} que califique ' \
         'el contenido {string}') do |email, id_contenido|
  respuesta = Faraday.get("/usuarios/pendientes_calificacion?email=#{ERB::Util.url_encode(email)}", nil, HEADERS_JSON)
  if respuesta.status == 200
    cuerpo = JSON.parse(respuesta.body)
    expect(cuerpo['pendiente_actual']).not_to eq(id_contenido)
  end
end

Entonces('la calificación se registra exitosamente') do
  expect(@response.status).to eq(201)
end

Entonces('la calificación de {string} para {string} es {int}') do |email, id_contenido, puntaje|
  expect(calificacion_de(email, id_contenido)).to eq(puntaje)
end

Entonces('la calificación es rechazada') do
  expect([400, 404]).to include(@response.status)
  expect(JSON.parse(@response.body)['error']).not_to be_nil
end

Entonces('la calificación no se registra') do
  expect(calificacion_de(@email, @id_contenido)).to be_nil
end
