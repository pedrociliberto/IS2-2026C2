def calificar_contenido_para_reporte(email, id_contenido, puntaje)
  notificar_visualizacion(email, id_contenido)
  calificar_contenido(email, id_contenido, puntaje)
end

# Convierte una fila de la tabla del Gherkin al formato del JSON del reporte:
# 'título' pasa a :titulo, 'identificador' a :id_contenido y likes/dislikes pasan a numero.
COLUMNAS_REPORTE = { 'título' => :titulo, 'identificador' => :id_contenido }.freeze

def reporte_esperado(fila)
  fila.to_h do |columna, valor|
    clave = COLUMNAS_REPORTE.fetch(columna, columna.to_sym)
    valor = valor.to_i if %w[likes dislikes].include?(columna)
    [clave, valor]
  end
end

Dado(
  'que existen los usuarios registrados {string}, {string} y {string}'
) do |email1, email2, email3|
  [email1, email2, email3].each do |email|
    registrar_usuario('Usuario', 'Test', email)
  end
end

Dado(
  'que la miniserie {string} con identificador {string} ' \
  'tiene {int} capítulos, de {string} a {string}'
) do |titulo, id_miniserie, cantidad, id_inicio, _id_fin|
  prefijo = id_inicio[/\A[A-Za-z]+/]
  numero_inicial = id_inicio[/\d+\z/].to_i

  (0...cantidad).each do |indice|
    episodio = MINISERIE_POR_DEFECTO.merge(
      id_serie: id_miniserie,
      titulo_serie: titulo,
      id_episodio: "#{prefijo}#{numero_inicial + indice}",
      numero_episodio: indice + 1,
      nombre_capitulo: "Capítulo #{indice + 1}"
    )
    cargar_episodio_de_miniserie(episodio)
  end
end

Dado('que {string} calificó el contenido {string} con {int}') do |email, id_contenido, puntaje|
  calificar_contenido_para_reporte(email, id_contenido, puntaje)
end

Dado(
  'que {string} calificó el capítulo {string} de la temporada {int} con {int}'
) do |email, id_capitulo, _temporada, puntaje|
  calificar_contenido_para_reporte(email, id_capitulo, puntaje)
end

Dado(
  'que {string} calificó los capítulos {string}, {string} y {string} con {int}'
) do |email, cap1, cap2, cap3, puntaje|
  [cap1, cap2, cap3].each do |cap|
    calificar_contenido_para_reporte(email, cap, puntaje)
  end
end

Dado(
  'que {string} calificó los capítulos {string} y {string} con {int}'
) do |email, cap1, cap2, puntaje|
  [cap1, cap2].each do |cap|
    calificar_contenido_para_reporte(email, cap, puntaje)
  end
end

Cuando('Netflix consulta el reporte de likes de {string}') do |id_contenido|
  @response = Faraday.get("/reportes?id_contenido=#{id_contenido}", nil, HEADERS_JSON)
  @respuesta_reporte = JSON.parse(@response.body, symbolize_names: true)
end

Cuando('Netflix consulta el reporte de likes sin indicar contenido') do
  @response = Faraday.get('/reportes', nil, HEADERS_JSON)
  @respuesta_reporte = JSON.parse(@response.body, symbolize_names: true)
end

Entonces('el reporte indica {int} likes') do |likes|
  expect(@response.status).to eq(200)
  expect(@respuesta_reporte[:likes]).to eq(likes)
end

Entonces(
  'el reporte incluye el identificador {string}, el título {string} y {int} likes'
) do |identificador, titulo, likes|
  expect(@response.status).to eq(200)
  expect(@respuesta_reporte[:id_contenido]).to eq(identificador)
  expect(@respuesta_reporte[:titulo]).to eq(titulo)
  expect(@respuesta_reporte[:likes]).to eq(likes)
end

Entonces('el reporte completo muestra en orden:') do |table|
  expect(@response.status).to eq(200)
  esperado = table.hashes.map { |fila| reporte_esperado(fila) }
  columnas_de_la_tabla = esperado.first.keys
  obtenido = @respuesta_reporte.map { |reporte| reporte.slice(*columnas_de_la_tabla) }
  expect(obtenido).to eq(esperado)
end

Entonces('la consulta falla indicando que el reporte es solo de películas, series y miniseries') do
  expect(@response.status).to eq(400)
  expect(@respuesta_reporte[:error]).to eq('El reporte es solo de películas, series y miniseries')
end

Entonces('la consulta falla indicando que el contenido no existe') do
  expect(@response.status).to eq(404)
  expect(@respuesta_reporte[:error]).to eq('El contenido no existe')
end
