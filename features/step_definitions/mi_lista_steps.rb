MENSAJES_MI_LISTA = {
  solo_obras: 'Solo se pueden agregar películas, series o miniseries',
  ya_en_lista: 'El contenido ya se encuentra en tu lista'
}.freeze

# TODO: reemplazar por GET al endpoint US13
def titulos_en_mi_lista(email)
  sistema = Sinatra::Application.settings.sistema_usuarios
  sistema.obtener_lista_de(email).contenidos.map(&:titulo)
end

def agregar_a_mi_lista(email, nombre_contenido)
  @response = Faraday.post('/mi-lista', { email:, nombre_contenido: }.to_json, HEADERS_JSON)
end

def cuerpo_de_respuesta
  JSON.parse(@response.body)
end

Dado('su lista de contenidos está vacía') do
  usuarios = JSON.parse(Faraday.get('/usuarios', nil, HEADERS_JSON).body)
  usuarios.each { |usuario| expect(titulos_en_mi_lista(usuario['email'])).to be_empty }
end

# rubocop:disable Metrics/ParameterLists
Dado(
  'que existe el capítulo {string} número {int} {string} de la temporada {int} ' \
  'de la serie {string} con identificador {string}'
) do |id_capitulo, numero, nombre, temporada, titulo, id_serie|
  registrar_episodio_de_serie(
    SERIE_POR_DEFECTO.merge(id_serie:, id_episodio: id_capitulo, numero_episodio: numero,
                            nombre_capitulo: nombre, temporada:, titulo_serie: titulo)
  )
end
# rubocop:enable Metrics/ParameterLists

Dado(
  'que existe el capítulo {string} número {int} {string} de la miniserie {string} ' \
  'con identificador {string}'
) do |id_capitulo, numero, nombre, titulo, id_miniserie|
  cargar_episodio_de_miniserie(
    MINISERIE_POR_DEFECTO.merge(id_serie: id_miniserie, id_episodio: id_capitulo,
                                numero_episodio: numero, nombre_capitulo: nombre,
                                titulo_serie: titulo)
  )
  expect(@response.status).to eq(201)
end

Dado('que {string} tiene {string} en su lista') do |email, nombre_contenido|
  agregar_a_mi_lista(email, nombre_contenido)
  expect(@response.status).to eq(201)
end

Dado('que existen {int} películas adicionales registradas en el sistema') do |cantidad|
  @titulos_adicionales = Array.new(cantidad) do |indice|
    titulo = "Película adicional #{indice + 1}"
    cargar_pelicula("PELIADICIONAL#{indice + 1}", titulo, 'Drama', 2010)
    expect(@response.status).to eq(201)
    titulo
  end
end

Cuando('{string} solicita agregar {string} a su lista') do |email, nombre_contenido|
  agregar_a_mi_lista(email, nombre_contenido)
end

Cuando('{string} solicita agregar las {int} películas a su lista') do |email, cantidad|
  expect(@titulos_adicionales.size).to eq(cantidad)
  @respuestas = @titulos_adicionales.map do |titulo|
    agregar_a_mi_lista(email, titulo)
  end
end

Entonces('la solicitud se completa con un mensaje de éxito') do
  expect(@response.status).to eq(201)
  expect(cuerpo_de_respuesta['titulo']).not_to be_nil
end

Entonces('todas las solicitudes se completan con un mensaje de éxito') do
  expect(@respuestas.map(&:status)).to all(eq(201))
end

Entonces(
  'la solicitud falla indicando que solo se pueden agregar películas, series o miniseries'
) do
  esperar_rechazo(400, MENSAJES_MI_LISTA[:solo_obras])
end

Entonces('la solicitud falla indicando que el contenido no existe en el sistema') do
  esperar_rechazo(404, MENSAJES_VISUALIZACION[:contenido_inexistente])
end

Entonces('se informa que el contenido ya se encuentra en su lista') do
  esperar_rechazo(409, MENSAJES_MI_LISTA[:ya_en_lista])
  expect(cuerpo_de_respuesta['titulo']).not_to be_nil
end

Entonces('la lista de {string} contiene {string}') do |email, titulo|
  expect(titulos_en_mi_lista(email)).to include(titulo)
end

Entonces('la lista de {string} sigue conteniendo {string}') do |email, titulo|
  expect(titulos_en_mi_lista(email)).to include(titulo)
end

Entonces('la lista de {string} no contiene {string}') do |email, titulo|
  expect(titulos_en_mi_lista(email)).not_to include(titulo)
end

Entonces('la lista de {string} contiene {string} una única vez') do |email, titulo|
  expect(titulos_en_mi_lista(email).count(titulo)).to eq(1)
end

Entonces('la lista de {string} contiene {int} contenidos') do |email, cantidad|
  expect(titulos_en_mi_lista(email).size).to eq(cantidad)
end
