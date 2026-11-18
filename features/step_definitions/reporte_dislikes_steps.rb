Cuando('Netflix consulta el reporte de {string}') do |id_contenido|
  @response = Faraday.get("/reportes?id_contenido=#{id_contenido}", nil, HEADERS_JSON)
  @respuesta_reporte = JSON.parse(@response.body, symbolize_names: true)
end

Cuando('Netflix consulta el reporte sin indicar contenido') do
  @response = Faraday.get('/reportes', nil, HEADERS_JSON)
  @respuesta_reporte = JSON.parse(@response.body, symbolize_names: true)
end

Entonces('el reporte indica {int} dislikes') do |dislikes|
  expect(@response.status).to eq(200)
  expect(@respuesta_reporte[:dislikes]).to eq(dislikes)
end

Entonces(
  'el reporte incluye el identificador {string}, el título {string}, {int} likes y {int} dislikes'
) do |identificador, titulo, likes, dislikes|
  expect(@response.status).to eq(200)
  expect(@respuesta_reporte[:identificador]).to eq(identificador)
  expect(@respuesta_reporte[:titulo]).to eq(titulo)
  expect(@respuesta_reporte[:likes]).to eq(likes)
  expect(@respuesta_reporte[:dislikes]).to eq(dislikes)
end
